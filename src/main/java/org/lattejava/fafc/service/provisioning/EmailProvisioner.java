/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module org.lattejava.fafc;
import module software.amazon.awssdk.services.sesv2;

/**
 * Creates and deletes what Amazon SES holds for one instance: a tenant and a configuration set, both named after the
 * durable id. SES keeps the bounces and complaints of each tenant apart, and stops a tenant from sending on its own
 * findings, so one instance cannot harm the email of another.
 *
 * <p>Every instance sends from the same domain identity, which is associated with each tenant. SES rejects a send
 * that names a tenant together with a configuration set of another tenant.
 */
public class EmailProvisioner {
  private final Poller poller;
  private final SesV2Client ses;
  private final ProvisioningSettings settings;

  public EmailProvisioner(ProvisioningSettings settings, SesV2Client ses, Poller poller) {
    this.poller = poller;
    this.ses = ses;
    this.settings = settings;
  }

  /**
   * Creates the instance's tenant and configuration set, and associates the set and the shared identity with the
   * tenant. Running it again for the same instance creates nothing.
   *
   * @param instance The instance.
   * @throws ProvisioningException If SES rejects a request, or does not know the new configuration set in time.
   */
  public void create(Instance instance) {
    String name = instance.durableId();
    try {
      try {
        ses.createTenant(request -> request.tenantName(name));
      } catch (AlreadyExistsException e) {
        // Created by an earlier run
      }

      try {
        ses.createConfigurationSet(request -> request.configurationSetName(name));
      } catch (AlreadyExistsException e) {
        // Created by an earlier run
      }

      associate(name, settings.emailIdentityARN());
    } catch (SesV2Exception e) {
      throw new ProvisioningException("Unable to create the SES tenant [" + name + "]", e);
    }

    // SES refuses to associate a configuration set for a short time after the set is created
    poller.await("SES to accept the configuration set [" + name + "]", () -> {
      try {
        associate(name, configurationSetARN(name));
        return true;
      } catch (BadRequestException e) {
        return false;
      } catch (SesV2Exception e) {
        throw new ProvisioningException("Unable to associate the SES configuration set [" + name + "] with its tenant", e);
      }
    });
  }

  /**
   * Deletes the instance's tenant and configuration set. Running it again for the same instance does nothing.
   *
   * @param instance The instance.
   * @throws ProvisioningException If SES rejects a request.
   */
  public void delete(Instance instance) {
    String name = instance.durableId();
    try {
      for (String arn : List.of(configurationSetARN(name), settings.emailIdentityARN())) {
        try {
          ses.deleteTenantResourceAssociation(request -> request.tenantName(name).resourceArn(arn));
        } catch (NotFoundException e) {
          // Deleted by an earlier run, or never created
        }
      }

      try {
        ses.deleteTenant(request -> request.tenantName(name));
      } catch (NotFoundException e) {
        // Deleted by an earlier run, or never created
      }

      try {
        ses.deleteConfigurationSet(request -> request.configurationSetName(name));
      } catch (NotFoundException e) {
        // Deleted by an earlier run, or never created
      }
    } catch (SesV2Exception e) {
      throw new ProvisioningException("Unable to delete the SES tenant [" + name + "]", e);
    }
  }

  private void associate(String tenant, String arn) {
    try {
      ses.createTenantResourceAssociation(request -> request.tenantName(tenant).resourceArn(arn));
    } catch (AlreadyExistsException e) {
      // Associated by an earlier run
    }
  }

  // The identity and the configuration sets are in the same account and region, so only the end of the ARN differs.
  private String configurationSetARN(String name) {
    String identity = settings.emailIdentityARN();
    return identity.substring(0, identity.indexOf(":identity/")) + ":configuration-set/" + name;
  }
}
