/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module org.lattejava.fafc;

import org.lattejava.web.Configuration;

/**
 * A simple service registry.
 */
public class Services {
  private static DatabaseService databaseService;
  private static DeploymentService deploymentService;
  private static MembershipService membershipService;
  private static OrganizationService organizationService;

  public static DatabaseService databaseService() {
    return databaseService;
  }

  public static DeploymentService deploymentService() {
    return deploymentService;
  }

  public static void initialize(Configuration config) {
    // The database service owns the connection pool and the jOOQ context, so it must exist before any service that
    // uses it.
    databaseService = new DatabaseService(config);
    deploymentService = new DeploymentService(databaseService);
    membershipService = new MembershipService(databaseService);
    organizationService = new OrganizationService(databaseService);
  }

  public static MembershipService membershipService() {
    return membershipService;
  }

  public static OrganizationService organizationService() {
    return organizationService;
  }

  public static void shutdown() {
    if (databaseService != null) {
      databaseService.close();
    }
  }
}
