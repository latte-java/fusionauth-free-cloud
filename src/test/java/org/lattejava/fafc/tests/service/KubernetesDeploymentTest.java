/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module org.lattejava.fafc;
import module org.testng;

import org.lattejava.fafc.service.provisioning.KubernetesDeployment.Metadata;
import org.lattejava.fafc.service.provisioning.KubernetesDeployment.Status;

import static org.testng.Assert.*;

@Test
public class KubernetesDeploymentTest {
  @Test(dataProvider = "deployments")
  public void ready(String what, Metadata metadata, Status status, boolean expected) {
    // Use case: A Deployment is ready only when the cluster has seen its newest version, every pod is of that version,
    // and a pod is available.
    assertEquals(new KubernetesDeployment(metadata, status).ready(), expected, what);
  }

  @DataProvider
  public Object[][] deployments() {
    return new Object[][]{
        {"a pod of the newest version is available", new Metadata(2L), new Status(1, 2L, 1, 1), true},
        {"the cluster is ahead of the version that was read", new Metadata(2L), new Status(1, 3L, 1, 1), true},
        {"the cluster has not seen the newest version", new Metadata(2L), new Status(1, 1L, 1, 1), false},
        {"the new pod is not available yet", new Metadata(2L), new Status(null, 2L, 1, 1), false},
        {"no pod is available", new Metadata(2L), new Status(0, 2L, 1, 1), false},
        {"only the old pod exists", new Metadata(2L), new Status(1, 2L, 1, null), false},
        {"no pod of the newest version exists", new Metadata(2L), new Status(1, 2L, 1, 0), false},
        {"the old pod is available while the new pod starts", new Metadata(2L), new Status(1, 2L, 2, 1), false},
        {"both pods are available and the old pod is not gone yet", new Metadata(2L), new Status(2, 2L, 2, 1), false},
        {"the pod count is missing", new Metadata(2L), new Status(1, 2L, null, 1), false},
        {"the cluster has observed nothing", new Metadata(2L), new Status(1, null, 1, 1), false},
        {"the version is missing", new Metadata(null), new Status(1, 2L, 1, 1), false},
        {"the status is missing", new Metadata(2L), null, false},
        {"the metadata is missing", null, new Status(1, 2L, 1, 1), false}
    };
  }
}
