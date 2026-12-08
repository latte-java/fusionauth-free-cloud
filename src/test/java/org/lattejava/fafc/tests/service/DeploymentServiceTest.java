/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import org.lattejava.fafc.tests.*;

import static org.testng.Assert.*;

@Test
public class DeploymentServiceTest extends BaseTest {
  private DeploymentService service;

  @BeforeClass
  public void beforeClass() {
    service = Services.deploymentService();
  }

  @Test
  public void create() {
    // Use case: Creating a deployment stores it for the organization, on its first step, with the creation time.
    Organization organization = insertOrganization("acme", "Acme");
    Instant before = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Deployment created = service.create(organization);

    // The returned deployment has the server-assigned fields.
    assertEquals(created.organizationId(), organization.id());
    assertTrue(created.durableId().matches("[a-z0-9]{32}"), created.durableId());
    assertEquals(created.state(), DeploymentState.CREATING_DATABASE);
    assertFalse(created.createdAt().isBefore(before));

    // The stored deployment is exactly what was returned.
    assertEquals(service.find(organization).orElseThrow(), created);
  }

  @Test
  public void find_absent() {
    // Use case: An organization with no deployment has nothing to find, even when another organization has one.
    Organization organization = insertOrganization("acme", "Acme");
    Organization other = insertOrganization("other", "Other");
    insertDeployment(other, DeploymentState.DONE);

    assertTrue(service.find(organization).isEmpty());
  }
}
