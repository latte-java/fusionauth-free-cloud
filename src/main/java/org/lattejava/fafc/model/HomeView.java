/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;
import module org.lattejava.fafc;

/**
 * Data shown on the account home page.
 */
public record HomeView(
    User viewer,
    String cloudId,   // third piece of the instance DNS name
    LocalDate created, // day the instance was created
    boolean owner,     // whether the viewer may delete the instance and repair its login
    String repair      // how a repair of the login ended, "done" or "failed", and null when none was asked for
) {
  public static final String DOMAIN = Instance.DOMAIN;
  private static final DateTimeFormatter CREATED_FORMAT = DateTimeFormatter.ofPattern("MMMM d, yyyy", Locale.US);

  public HomeView {
    repair = "done".equals(repair) || "failed".equals(repair) ? repair : null;
  }

  /**
   * @return The address of the instance's admin pages, with the hint that logs the viewer in with their FusionAuth
   *     Free Cloud account, and so without the instance's own login page.
   */
  public String adminURL() {
    return url() + "/admin/?idp_hint=" + LoginProvisioner.IDENTITY_PROVIDER_ID;
  }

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
