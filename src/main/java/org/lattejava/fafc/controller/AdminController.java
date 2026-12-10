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
 * The pages for the admins of FusionAuth Free Cloud. The routes let only an admin reach them.
 */
public class AdminController {
  private final DeploymentService deploymentService;
  private final OIDC<User> oidc;
  private final JTETemplates templates;

  public AdminController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
    this.deploymentService = Services.deploymentService();
  }

  public void deployments(HTTPRequest req, HTTPResponse res) throws IOException {
    // The page shows the cluster as it is right now
    res.setHeader("Cache-Control", "no-store");
    templates.html("pages/admin/deployments.jte", req, res,
        Map.of(
            "view", DeploymentsView.of(oidc.user(), deploymentService.listActive())
        )
    );
  }
}
