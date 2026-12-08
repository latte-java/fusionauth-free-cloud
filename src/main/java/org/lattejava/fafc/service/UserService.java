/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.jwt;

public class UserService {
  /**
   * Convert a JWT to a User. The `sub` claim carries the FusionAuth user UUID.
   *
   * @param jwt The JWT to convert.
   * @return The User.
   */
  public static User toUser(JWT jwt) {
    String sub = jwt.getString("sub");
    if (sub == null) {
      throw new IllegalStateException("JWT missing required [sub] claim");
    }

    return new User(UUID.fromString(sub), jwt.getString("email"));
  }
}
