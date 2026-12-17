/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.security;

import module java.base;
import module org.lattejava.http;
import module org.lattejava.web;

/**
 * Starts a registration at FusionAuth. FusionAuth's registration page takes the same request as its login page and
 * finishes at the same callback, so this is the OIDC login start pointed at the registration page.
 * <p>
 * A visitor that already has a session is sent to their account instead, which checks the session.
 */
public class RegistrationStart implements Middleware {
  public static final String FUSIONAUTH_PATH = "/oauth2/register";
  public static final String PATH = "/register";
  private final Middleware start;
  private final TokenReader tokenReader;

  /**
   * @param config  The IdP configuration that the login uses.
   * @param browser The browser settings that the login uses.
   */
  public RegistrationStart(OIDCConfig config, BrowserSettings browser) {
    // FusionAuth serves the registration page on the host of the authorize endpoint, at a fixed path
    OIDCConfig registrationConfig = new OIDCConfig(config.issuer(), config.authorizeEndpoint().resolve(FUSIONAUTH_PATH),
        config.tokenEndpoint(), config.userinfoEndpoint(), config.jwksEndpoint(), config.logoutEndpoint(),
        config.introspectionEndpoint(), config.clientId(), config.clientSecret(), config.scopes(), config.roleExtractor(),
        config.validateAccessToken(), config.publicClient(), config.accessTokenValidator());
    BrowserSettings registrationBrowser = new BrowserSettings(browser.tokenReader(), browser.tokenWriter(),
        browser.stateCookieName(), browser.returnToCookieName(), PATH, browser.callbackPath(), browser.logoutPath(),
        browser.logoutReturnPath(), browser.postLoginPage(), browser.postLogoutPage(), browser.errorPage(),
        browser.forbiddenHandler(), browser.unavailableHandler());

    this.start = OIDC.sessionEndpoints(registrationConfig, registrationBrowser);
    this.tokenReader = browser.tokenReader();
  }

  @Override
  public void handle(HTTPRequest req, HTTPResponse res, MiddlewareChain chain) throws Exception {
    // The start is only used for its own path. The login's session endpoints handle the callback and the logout.
    if (!PATH.equals(req.getPath())) {
      chain.next(req, res);
      return;
    }

    Tokens tokens = tokenReader.read(req);
    if (tokens.accessToken() != null || tokens.refreshToken() != null) {
      res.sendRedirect(OrganizationSecurity.HOME_PATH, 303);
      return;
    }

    start.handle(req, res, chain);
  }
}
