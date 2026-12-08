/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * A user's membership in an organization.
 */
public record Member(
    UUID organizationId,
    UUID userId,      // FusionAuth user UUID
    Role role,
    MembershipState state,
    UUID invitedBy,   // FusionAuth user UUID of the inviter, null for the creator of the organization
    Instant invitedAt,
    Instant joinedAt
) {
}
