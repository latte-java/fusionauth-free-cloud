/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module org.lattejava.fafc;
import module software.amazon.awssdk.services.cloudfront;
import module software.amazon.awssdk.services.route53;

import software.amazon.awssdk.services.cloudfront.model.Parameter;
import software.amazon.awssdk.services.route53.model.Change;

/**
 * Makes an instance reachable from the internet: a CloudFront distribution tenant that holds the instance's names, and
 * the DNS record of the cloud name.
 *
 * <p>The durable name needs no DNS record of its own. The record {@code *.durable} already points every durable name
 * at CloudFront, and the tenant is what makes CloudFront answer for this one.
 */
public class EdgeProvisioner {
  public static final String DURABLE_ID_PARAMETER = "durableId";
  public static final long RECORD_TTL_SECONDS = 300;
  private static final String TENANT_DEPLOYED = "Deployed";
  private final CloudFrontClient cloudFront;
  private final Poller poller;
  private final Route53Client route53;
  private final ProvisioningSettings settings;

  public EdgeProvisioner(ProvisioningSettings settings, CloudFrontClient cloudFront, Route53Client route53, Poller poller) {
    this.cloudFront = cloudFront;
    this.poller = poller;
    this.route53 = route53;
    this.settings = settings;
  }

  /**
   * Waits until CloudFront has deployed a tenant.
   *
   * @param tenantId The id of the tenant, from {@link #createTenant(Instance)}.
   * @throws ProvisioningException If CloudFront does not deploy the tenant in time.
   */
  public void awaitTenant(String tenantId) {
    poller.await("CloudFront to deploy the tenant [" + tenantId + "]",
        () -> TENANT_DEPLOYED.equals(cloudFront.getDistributionTenant(request -> request.identifier(tenantId)).distributionTenant().status()));
  }

  /**
   * Points the cloud name at the durable name. A record that is already there is never replaced. Running it again
   * for the same instance finds its own record and does nothing.
   * <p>
   * This does not wait for the record to reach every Route 53 name server. The zone has a wildcard record that sends
   * every cloud name to CloudFront, so the name already resolves, and to the same place, while the record spreads.
   *
   * @param instance The instance.
   * @throws ProvisioningException If the cloud name already points anywhere else, or Route 53 rejects the record.
   */
  public void createRecord(Instance instance) {
    ResourceRecordSet record = ResourceRecordSet.builder()
                                                .name(instance.cloudHost())
                                                .type(RRType.CNAME)
                                                .ttl(RECORD_TTL_SECONDS)
                                                .resourceRecords(ResourceRecord.builder().value(instance.durableHost()).build())
                                                .build();

    // CREATE fails if the name holds any record, so a name that is in use can never be taken over
    Change change = Change.builder().action(ChangeAction.CREATE).resourceRecordSet(record).build();

    try {
      Optional<ResourceRecordSet> existing = findRecord(instance);
      if (existing.isPresent()) {
        if (pointsAt(existing.get(), instance.durableHost())) {
          return;
        }

        throw new ProvisioningException("The DNS record [" + instance.cloudHost() + "] already exists and points at [" +
            existing.get().resourceRecords().stream().map(ResourceRecord::value).collect(Collectors.joining(", ")) + "]");
      }

      route53.changeResourceRecordSets(request -> request.hostedZoneId(settings.zoneId())
                                                         .changeBatch(batch -> batch.changes(change)));
    } catch (Route53Exception e) {
      throw new ProvisioningException("Unable to create the DNS record [" + instance.cloudHost() + "]", e);
    }
  }

  /**
   * Creates the instance's distribution tenant, which holds the durable name and the cloud name. This does not wait
   * for CloudFront to deploy it, which {@link #awaitTenant(String)} does. Running it again for the same instance
   * finds the tenant and creates nothing.
   *
   * @param instance The instance.
   * @return The id of the tenant.
   * @throws ProvisioningException If CloudFront rejects the tenant.
   */
  public String createTenant(Instance instance) {
    try {
      return findTenant(instance).orElseGet(() -> cloudFront.createDistributionTenant(
          request -> request.distributionId(settings.distributionId())
                            .connectionGroupId(settings.connectionGroupId())
                            .name(instance.durableId())
                            .domains(domain(instance.durableHost()), domain(instance.cloudHost()))
                            .parameters(Parameter.builder().name(DURABLE_ID_PARAMETER).value(instance.durableId()).build())
                            .enabled(true)).distributionTenant().id());
    } catch (CloudFrontException e) {
      throw new ProvisioningException("Unable to create the CloudFront tenant for [" + instance.durableHost() + "]", e);
    }
  }

  /**
   * Deletes the record that points the cloud name at the durable name, and waits until every Route 53 name server has
   * dropped it. A record for the cloud name that points anywhere else belongs to another instance, and is left
   * alone. Running it again for the same instance does nothing.
   *
   * @param instance The instance.
   * @throws ProvisioningException If Route 53 rejects the change, or the change does not spread in time.
   */
  public void deleteRecord(Instance instance) {
    String changeId;
    try {
      Optional<ResourceRecordSet> record = findRecord(instance).filter(set -> pointsAt(set, instance.durableHost()));
      if (record.isEmpty()) {
        return;
      }

      // A record is deleted by sending back exactly what Route 53 holds
      Change change = Change.builder().action(ChangeAction.DELETE).resourceRecordSet(record.get()).build();
      changeId = route53.changeResourceRecordSets(request -> request.hostedZoneId(settings.zoneId())
                                                                    .changeBatch(batch -> batch.changes(change)))
                        .changeInfo()
                        .id();
    } catch (Route53Exception e) {
      throw new ProvisioningException("Unable to delete the DNS record [" + instance.cloudHost() + "]", e);
    }

    poller.await("the DNS record [" + instance.cloudHost() + "] to be dropped",
        () -> route53.getChange(request -> request.id(changeId)).changeInfo().status() == ChangeStatus.INSYNC);
  }

  /**
   * Deletes the instance's distribution tenant. CloudFront only deletes a tenant that is turned off, so the tenant is
   * turned off first, and deleted once CloudFront has deployed that change. Running it again for the same instance
   * carries on from wherever it stopped, and does nothing if the tenant is gone.
   *
   * @param instance The instance.
   * @throws ProvisioningException If CloudFront rejects a request, or does not deploy the change in time.
   */
  public void deleteTenant(Instance instance) {
    String tenantId;
    try {
      GetDistributionTenantByDomainResponse found = cloudFront.getDistributionTenantByDomain(request -> request.domain(instance.durableHost()));
      DistributionTenant tenant = found.distributionTenant();
      tenantId = tenant.id();
      if (!Boolean.FALSE.equals(tenant.enabled())) {
        // Everything but the switch is sent back as it is, so that turning the tenant off changes nothing else
        cloudFront.updateDistributionTenant(request -> request.id(tenantId)
                                                              .ifMatch(found.eTag())
                                                              .distributionId(tenant.distributionId())
                                                              .connectionGroupId(tenant.connectionGroupId())
                                                              .domains(tenant.domains().stream().map(result -> domain(result.domain())).toList())
                                                              .parameters(tenant.parameters())
                                                              .enabled(false));
      }
    } catch (EntityNotFoundException e) {
      return;
    } catch (CloudFrontException e) {
      throw new ProvisioningException("Unable to turn off the CloudFront tenant for [" + instance.durableHost() + "]", e);
    }

    // The version of the tenant that CloudFront deployed is the one that the delete must name. A read just after the
    // change can still show the tenant as it was, turned on and deployed, so the wait is for a tenant that is off.
    AtomicReference<String> deployedVersion = new AtomicReference<>();
    poller.await("CloudFront to turn off the tenant [" + tenantId + "]", () -> {
      GetDistributionTenantResponse current = cloudFront.getDistributionTenant(request -> request.identifier(tenantId));
      deployedVersion.set(current.eTag());
      return Boolean.FALSE.equals(current.distributionTenant().enabled()) && TENANT_DEPLOYED.equals(current.distributionTenant().status());
    });

    try {
      cloudFront.deleteDistributionTenant(request -> request.id(tenantId).ifMatch(deployedVersion.get()));
    } catch (EntityNotFoundException e) {
      // Already gone
    } catch (CloudFrontException e) {
      throw new ProvisioningException("Unable to delete the CloudFront tenant for [" + instance.durableHost() + "]", e);
    }
  }

  private DomainItem domain(String name) {
    return DomainItem.builder().domain(name).build();
  }

  // The CNAME record of the cloud name, if the zone holds one.
  private Optional<ResourceRecordSet> findRecord(Instance instance) {
    return route53.listResourceRecordSets(request -> request.hostedZoneId(settings.zoneId())
                                                            .startRecordName(instance.cloudHost())
                                                            .startRecordType(RRType.CNAME)
                                                            .maxItems("1"))
                  .resourceRecordSets()
                  .stream()
                  .filter(set -> set.type() == RRType.CNAME && sameName(set.name(), instance.cloudHost()))
                  .findFirst();
  }

  // A tenant is found by its durable name, which no other tenant can ever hold.
  private Optional<String> findTenant(Instance instance) {
    try {
      return Optional.of(cloudFront.getDistributionTenantByDomain(request -> request.domain(instance.durableHost())).distributionTenant().id());
    } catch (EntityNotFoundException e) {
      return Optional.empty();
    }
  }

  private boolean pointsAt(ResourceRecordSet record, String host) {
    return record.resourceRecords().stream().anyMatch(value -> sameName(value.value(), host));
  }

  // Route 53 returns names with a dot at the end
  private boolean sameName(String left, String right) {
    return left.replaceAll("\\.$", "").equalsIgnoreCase(right.replaceAll("\\.$", ""));
  }
}
