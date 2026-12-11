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
 * The deployment progress page, the status that the page polls, and the repair of the instance's login. All need
 * {@link OrganizationSecurity} to have run.
 */
public class DeploymentController {
  private static final System.Logger LOG = System.getLogger(DeploymentController.class.getName());
  private final DeploymentService deploymentService;
  private final MembershipService membershipService;
  private final OIDC<User> oidc;
  private final JTETemplates templates;

  public DeploymentController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
    this.deploymentService = Services.deploymentService();
    this.membershipService = Services.membershipService();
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

  /**
   * Repairs the login of the organization's instance. It needs {@link OrganizationSecurity#deployed()} to have run.
   * Only an owner may repair. The account home page then says how it ended.
   */
  public void repairLogin(HTTPRequest req, HTTPResponse res) {
    Organization organization = OrganizationSecurity.organization(req);
    if (!membershipService.isOwner(organization.id(), oidc.user())) {
      res.setStatus(403);
      return;
    }

    String result = "done";
    try {
      deploymentService.repairLogin(organization);
    } catch (ProvisioningException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to repair the login of the instance of the cloud id [" + organization.cloudId() + "]", e);
      result = "failed";
    }

    res.sendRedirect(OrganizationSecurity.HOME_PATH + "?repair=" + result, 303);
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
