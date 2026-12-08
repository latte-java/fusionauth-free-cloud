/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module org.lattejava.json;

/**
 * A database login. It is also the JSON document that RDS keeps in the Secrets Manager secret of the admin login.
 */
@JSON
public record DatabaseCredentials(String username, String password) {
  /**
   * Leaves out the password.
   */
  @Override
  public String toString() {
    return "DatabaseCredentials[username=[" + username + "]]";
  }
}
