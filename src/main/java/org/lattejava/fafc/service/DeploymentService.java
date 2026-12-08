/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

public class DeploymentService {
  private final DatabaseService databaseService;
  private final ProvisioningService provisioningService;

  public DeploymentService(DatabaseService databaseService, ProvisioningService provisioningService) {
    this.databaseService = databaseService;
    this.provisioningService = provisioningService;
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
}
