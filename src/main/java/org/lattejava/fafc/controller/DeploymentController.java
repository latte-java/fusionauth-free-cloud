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
 * The deployment progress page and the status that the page polls. Both need {@link OrganizationSecurity} to have run.
 */
public class DeploymentController {
  private final DeploymentService deploymentService;
  private final JTETemplates templates;

  public DeploymentController(JTETemplates templates) {
    this.templates = templates;
    this.deploymentService = Services.deploymentService();
  }

  public void progress(HTTPRequest req, HTTPResponse res) throws IOException {
    Organization organization = OrganizationSecurity.organization(req);
    DeploymentState state = state(organization);
    if (state == DeploymentState.DONE) {
      res.sendRedirect(OrganizationSecurity.HOME_PATH, 303);
      return;
    }

    // An instance that is being deleted has no steps to show
    String template = state == DeploymentState.DELETING ? "pages/deployment/deleting.jte" : "pages/deployment/progress.jte";
    templates.html(template, req, res,
        Map.of(
            "view", new DeploymentView(organization.cloudId(), state)
        )
    );
  }

  public void status(HTTPRequest req, HTTPResponse res) throws IOException {
    DeploymentState state = state(OrganizationSecurity.organization(req));
    res.setStatus(200);
    res.setContentType("application/json");
    res.setHeader("Cache-Control", "no-store");
    // The state is an enum name, so it needs no JSON escaping
    res.getWriter().write("{\"state\":\"" + state.name() + "\"}");
  }

  // An organization whose deployment was never recorded is shown as being on the first step.
  private DeploymentState state(Organization organization) {
    return deploymentService.find(organization).map(Deployment::state).orElse(DeploymentState.CREATING_DATABASE);
  }
}
