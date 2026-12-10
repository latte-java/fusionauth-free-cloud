/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.security;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;
import module org.lattejava.web;

/**
 * Requires the logged in user to belong to an organization. A user without one is sent to the form that creates one,
 * unless the user is an admin, who is sent to the admin pages and so never has to create one. It must run after the
 * OIDC authentication middleware.
 * <p>
 * {@link #deployed()} adds a second check, for pages that need the organization's instance to exist.
 */
public class OrganizationSecurity implements Middleware {
  public static final String ADMIN_PATH = "/account/admin/deployments/";
  public static final String DEPLOYMENT_PROGRESS_PATH = "/account/deployment/progress";
  public static final String HOME_PATH = "/account/";
  public static final String NEW_ORGANIZATION_PATH = "/account/organizations/new";
  /**
   * Request attribute that holds the user's {@link Organization} after this middleware passes the request on.
   */
  public static final String ORGANIZATION_ATTRIBUTE = "organizationSecurity.organization";
  private final DeploymentService deploymentService;
  private final OIDC<User> oidc;
  private final OrganizationService organizationService;

  public OrganizationSecurity(OIDC<User> oidc) {
    this.oidc = oidc;
    this.deploymentService = Services.deploymentService();
    this.organizationService = Services.organizationService();
  }

  /**
   * @param req A request that has passed through this middleware.
   * @return The organization of the logged in user.
   */
  public static Organization organization(HTTPRequest req) {
    return (Organization) req.getAttribute(ORGANIZATION_ATTRIBUTE);
  }

  /**
   * @return A middleware that makes the same check as this one, and then requires the organization's deployment to be
   *     done. A user whose deployment is not done is sent to the deployment progress page.
   */
  public Middleware deployed() {
    return (req, res, chain) -> handle(req, res, (nextReq, nextRes) -> {
      Optional<Deployment> deployment = deploymentService.find(organization(nextReq));
      if (deployment.isEmpty() || deployment.get().state() != DeploymentState.DONE) {
        nextRes.sendRedirect(DEPLOYMENT_PROGRESS_PATH, 303);
        return;
      }

      chain.next(nextReq, nextRes);
    });
  }

  @Override
  public void handle(HTTPRequest req, HTTPResponse res, MiddlewareChain chain) throws Exception {
    // A user can belong to many organizations, but nothing lets them pick one yet. Use the first.
    User user = oidc.user();
    List<Organization> organizations = organizationService.listForUser(user);
    if (organizations.isEmpty()) {
      res.sendRedirect(user.admin() ? ADMIN_PATH : NEW_ORGANIZATION_PATH, 303);
      return;
    }

    req.setAttribute(ORGANIZATION_ATTRIBUTE, organizations.getFirst());
    chain.next(req, res);
  }
}
