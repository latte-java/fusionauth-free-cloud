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
  private static final String DEPLOYMENTS_PATH = "/account/admin/deployments/";
  private static final System.Logger LOG = System.getLogger(AdminController.class.getName());
  private final DeploymentService deploymentService;
  private final OIDC<User> oidc;
  private final OrganizationService organizationService;
  private final JTETemplates templates;

  public AdminController(OIDC<User> oidc, JTETemplates templates) {
    this.oidc = oidc;
    this.templates = templates;
    this.deploymentService = Services.deploymentService();
    this.organizationService = Services.organizationService();
  }

  /**
   * Deletes the organization with the cloud id in the path, and its instance, whoever owns it. Only a deployment that
   * is done can be deleted. One that is still being created, or is already being deleted, is left as it is.
   */
  public void delete(HTTPRequest req, HTTPResponse res) {
    Optional<Organization> organization = organizationService.findByCloudId((String) req.getAttribute("cloudId"));
    if (organization.isEmpty()) {
      res.setStatus(404);
      return;
    }

    boolean done = deploymentService.find(organization.get()).map(deployment -> deployment.state() == DeploymentState.DONE).orElse(false);
    if (done) {
      LOG.log(System.Logger.Level.INFO, "The admin [" + oidc.user().userId() + "] is deleting the cloud id [" + organization.get().cloudId() + "]");
      deploymentService.delete(organization.get());
    }

    res.sendRedirect(DEPLOYMENTS_PATH, 303);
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
