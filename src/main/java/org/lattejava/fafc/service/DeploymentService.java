/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

public class DeploymentService {
  private final DatabaseService databaseService;

  public DeploymentService(DatabaseService databaseService) {
    this.databaseService = databaseService;
  }

  /**
   * Records a new deployment for the organization, in its first state. Nothing creates the instance yet, so the
   * deployment stays in that state.
   *
   * @param organization The organization that the instance is for.
   * @return The stored deployment.
   */
  public Deployment create(Organization organization) {
    // Timestamps are stored in milliseconds, so truncate to return exactly what is stored
    Instant now = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Deployment deployment = new Deployment(organization.id(), DeploymentState.CREATING_DATABASE, now);
    databaseService.insertDeployment(deployment);
    return deployment;
  }

  public Optional<Deployment> find(Organization organization) {
    return databaseService.findDeployment(organization.id());
  }
}
