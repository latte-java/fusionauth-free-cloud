/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * The creation of an organization's FusionAuth instance. An organization has at most one.
 */
public record Deployment(
    UUID organizationId,
    String durableId, // 32 random lowercase letters and digits that name everything the instance owns
    DeploymentState state,
    Instant createdAt
) {
}
