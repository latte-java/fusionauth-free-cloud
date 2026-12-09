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
  private static ProvisioningService provisioningService;
  private static TimesheetService timesheetService;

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
    provisioningService = new ProvisioningService(config, databaseService);
    deploymentService = new DeploymentService(databaseService, provisioningService);
    membershipService = new MembershipService(databaseService);
    organizationService = new OrganizationService(databaseService);
    timesheetService = new TimesheetService(TimesheetService.TIMESHEET);

    // Both run in the background and do nothing when provisioning is off
    provisioningService.startImageCache();
    provisioningService.resume();
  }

  public static MembershipService membershipService() {
    return membershipService;
  }

  public static OrganizationService organizationService() {
    return organizationService;
  }

  public static ProvisioningService provisioningService() {
    return provisioningService;
  }

  public static TimesheetService timesheetService() {
    return timesheetService;
  }

  public static void shutdown() {
    // Provisioning uses the database, so it stops first
    if (provisioningService != null) {
      provisioningService.close();
    }

    if (databaseService != null) {
      databaseService.close();
    }
  }
}
