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
    DeploymentState state,
    Instant createdAt
) {
}
