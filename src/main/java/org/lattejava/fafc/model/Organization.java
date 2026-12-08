/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * An organization, which owns one Free Cloud instance. The {@code id} is the identity. The {@code cloudId} is unique
 * and is the DNS label of the instance. The {@code name} is for display only and is not unique.
 */
public record Organization(
    UUID id,
    String cloudId,
    String name,
    Instant createdAt
) {
  public Organization {
    cloudId = cloudId != null ? cloudId.trim().toLowerCase(Locale.ROOT) : null;
    name = name != null ? name.trim() : null;
  }
}
