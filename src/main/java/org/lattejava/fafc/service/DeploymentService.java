/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

import org.lattejava.fafc.model.Member;

public class DeploymentService {
  private final DatabaseService databaseService;
  private final ProvisioningService provisioningService;
  private final UserService userService;

  public DeploymentService(DatabaseService databaseService, ProvisioningService provisioningService, UserService userService) {
    this.databaseService = databaseService;
    this.provisioningService = provisioningService;
    this.userService = userService;
  }

  /**
   * Records a new deployment for the organization, in its first state and with a new durable id, then starts creating
   * the instance in the background. If provisioning is off, the deployment stays in its first state.
   *
   * @param organization The organization that the instance is for.
   * @return The stored deployment, as it was before the background work began.
   */
  public Deployment create(Organization organization) {
    // Timestamps are stored in milliseconds, so truncate to return exactly what is stored
    Instant now = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Deployment deployment = new Deployment(organization.id(), Instance.newDurableId(), DeploymentState.CREATING_DATABASE, now);
    databaseService.insertDeployment(deployment);
    provisioningService.start(organization, deployment);
    return deployment;
  }

  /**
   * Deletes the organization and its instance. The instance is deleted in the background, and the organization is
   * deleted once the instance is gone. Until then the deployment is in the {@link DeploymentState#DELETING} state.
   * <p>
   * If provisioning is off, or the organization has no deployment, there is no instance that this app can delete, and
   * the organization is deleted at once.
   *
   * @param organization The organization to delete.
   */
  public void delete(Organization organization) {
    Optional<Deployment> deployment = find(organization);
    if (deployment.isEmpty() || !provisioningService.enabled()) {
      databaseService.deleteOrganization(organization.id());
      return;
    }

    databaseService.updateDeploymentState(organization.id(), DeploymentState.DELETING);
    provisioningService.startDelete(organization, deployment.get());
  }

  public Optional<Deployment> find(Organization organization) {
    return databaseService.findDeployment(organization.id());
  }

  /**
   * Repairs how the members of the organization log in to its instance. See
   * {@link ProvisioningService#repairLogin(Organization)}. If provisioning is off, there is no instance to repair,
   * and this does nothing.
   *
   * @param organization The organization.
   * @throws ProvisioningException If the login cannot be repaired.
   */
  public void repairLogin(Organization organization) {
    if (provisioningService.enabled()) {
      provisioningService.repairLogin(organization);
    }
  }

  /**
   * Lists every deployment that is done, and so has an instance that should be running, with what the EKS cluster
   * holds for it and the emails of the organization's members. The cluster and FusionAuth are asked on every call.
   *
   * @return The deployments, ordered by cloud id.
   */
  public List<DeploymentStatus> listActive() {
    Map<UUID, Deployment> deployments = new HashMap<>();
    for (Deployment deployment : databaseService.listDeployments(DeploymentState.DONE)) {
      deployments.put(deployment.organizationId(), deployment);
    }

    // An organization that was deleted between the two queries is left out
    List<Organization> organizations = databaseService.listOrganizations(deployments.keySet());
    List<Instance> instances = organizations.stream().map(organization -> new Instance(organization, deployments.get(organization.id()))).toList();
    Map<String, ClusterState> states = provisioningService.clusterStates(instances);

    // The members of every listed organization, and their emails, which only FusionAuth holds
    List<Member> members = databaseService.listMembers(organizations.stream().map(Organization::id).toList());
    Map<UUID, String> emails = userService.emails(members.stream().map(Member::userId).toList());

    List<DeploymentStatus> statuses = new ArrayList<>();
    for (Organization organization : organizations) {
      Deployment deployment = deployments.get(organization.id());
      List<String> memberEmails = members.stream()
                                         .filter(member -> member.organizationId().equals(organization.id()))
                                         .map(member -> emails.get(member.userId()))
                                         .filter(Objects::nonNull)
                                         .sorted()
                                         .toList();
      statuses.add(new DeploymentStatus(organization, deployment, states.get(deployment.durableId()), memberEmails));
    }

    return statuses;
  }
}
