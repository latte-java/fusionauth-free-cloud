/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * A deployment as the database records it, together with what the EKS cluster holds for it.
 */
public record DeploymentStatus(
    Organization organization,
    Deployment deployment,
    ClusterState cluster, // UNKNOWN if the cluster was not asked or did not answer
    List<String> emails   // of the organization's members, sorted. Lacks any that FusionAuth did not return
) {
}
