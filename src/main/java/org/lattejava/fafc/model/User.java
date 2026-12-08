/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * The signed-in user.
 */
public record User(
    UUID userId,  // FusionAuth user UUID (sub claim)
    String email  // primary identifier
) {
  public User {
    email = email != null ? email.trim().toLowerCase() : null;
  }

  /**
   * @return The first character of the email, shown in the avatar.
   */
  public String initial() {
    return email != null && !email.isEmpty() ? email.substring(0, 1) : "";
  }
}
