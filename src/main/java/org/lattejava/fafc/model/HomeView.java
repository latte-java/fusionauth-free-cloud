/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * Data shown on the account home page.
 */
public record HomeView(
    User viewer,
    String cloudId,   // third piece of the instance DNS name
    LocalDate created, // day the instance was created
    boolean owner      // whether the viewer may delete the instance
) {
  public static final String DOMAIN = Instance.DOMAIN;
  private static final DateTimeFormatter CREATED_FORMAT = DateTimeFormatter.ofPattern("MMMM d, yyyy", Locale.US);

  public String createdDisplay() {
    return CREATED_FORMAT.format(created);
  }

  public String host() {
    return cloudId + "." + DOMAIN;
  }

  public String url() {
    return "https://" + host();
  }
}
