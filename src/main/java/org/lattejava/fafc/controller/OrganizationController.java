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
 * The form that a user without an organization must complete, and the deletion of an organization. A user that
 * already has an organization is sent to the account home page, so nobody can create a second one here.
 */
public class OrganizationController {
  private final DeploymentService deploymentService;
  private final MembershipService membershipService;
  private final OIDC<User> oidc;
  private final OrganizationService organizationService;
  private final JTETemplates templates;

  public OrganizationController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
    this.deploymentService = Services.deploymentService();
    this.membershipService = Services.membershipService();
    this.organizationService = Services.organizationService();
  }

  public void create(HTTPRequest req, HTTPResponse res) throws IOException {
    User user = oidc.user();
    if (hasOrganization(user)) {
      res.sendRedirect(OrganizationSecurity.HOME_PATH, 303);
      return;
    }

    Organization input = new Organization(null, req.getParameter("cloud_id"), req.getParameter("name"), null);
    try {
      Organization organization = organizationService.create(input, user);
      deploymentService.create(organization);
      res.sendRedirect(OrganizationSecurity.DEPLOYMENT_PROGRESS_PATH, 303);
    } catch (ValidationException e) {
      renderForm(req, res, user, input, e.errors());
    }
  }

  /**
   * Deletes the user's organization and its instance. It needs {@link OrganizationSecurity#deployed()} to have run.
   * Only an owner may delete. The account home page then sends the user wherever the deletion has got to.
   */
  public void delete(HTTPRequest req, HTTPResponse res) {
    Organization organization = OrganizationSecurity.organization(req);
    if (!membershipService.isOwner(organization.id(), oidc.user())) {
      res.setStatus(403);
      return;
    }

    deploymentService.delete(organization);
    res.sendRedirect(OrganizationSecurity.HOME_PATH, 303);
  }

  public void newForm(HTTPRequest req, HTTPResponse res) throws IOException {
    User user = oidc.user();
    if (hasOrganization(user)) {
      res.sendRedirect(OrganizationSecurity.HOME_PATH, 303);
      return;
    }

    renderForm(req, res, user, new Organization(null, null, null, null), new Errors());
  }

  private boolean hasOrganization(User user) {
    return !organizationService.listForUser(user).isEmpty();
  }

  private void renderForm(HTTPRequest req, HTTPResponse res, User user, Organization input, Errors errors) throws IOException {
    templates.html("pages/organizations/new.jte", req, res,
        Map.of(
            "viewer", user,
            "name", input.name() == null ? "" : input.name(),
            "cloudId", input.cloudId() == null ? "" : input.cloudId(),
            "errors", errors
        )
    );
  }
}
