/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.controller;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;
import module org.lattejava.web;

public class HomeController {
  // Cloud ids are not stored yet, so every account shows this one until provisioning is built.
  private static final String PLACEHOLDER_CLOUD_ID = "acme";
  private final OIDC<User> oidc;
  private final JTETemplates templates;

  public HomeController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
  }

  public void home(HTTPRequest req, HTTPResponse res) throws IOException {
    User user = oidc.user();
    templates.html("pages/home.jte", req, res,
        Map.of(
            "view", new HomeView(user, PLACEHOLDER_CLOUD_ID, LocalDate.now())
        )
    );
  }
}
