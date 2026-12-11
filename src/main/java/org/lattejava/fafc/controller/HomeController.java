/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.controller;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;
import module org.lattejava.web;

/**
 * The account home page. It needs {@link OrganizationSecurity} to have run.
 */
public class HomeController {
  private final MembershipService membershipService;
  private final OIDC<User> oidc;
  private final JTETemplates templates;

  public HomeController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
    this.membershipService = Services.membershipService();
  }

  public void home(HTTPRequest req, HTTPResponse res) throws IOException {
    User user = oidc.user();
    Organization organization = OrganizationSecurity.organization(req);
    LocalDate created = LocalDate.ofInstant(organization.createdAt(), ZoneOffset.UTC);
    templates.html("pages/home.jte", req, res,
        Map.of(
            "view", new HomeView(user, organization.cloudId(), created, membershipService.isOwner(organization.id(), user), req.getParameter("repair"))
        )
    );
  }
}
