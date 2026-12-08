/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module org.lattejava.web;
import module org.testng;

@Test
public class MainTest extends BaseTest {
  @Test
  public void getSlash() {
    // Use case: The root path sends the browser to the account home page.
    test.get("/")
        .assertRedirect(301, "/account/");
  }

  @Test
  public void health() {
    // Use case: The health check answers without a login.
    var string = new StringBodyAsserter();
    test.get("/health")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.equalTo("OK"));
  }

  @Test
  public void home() throws Exception {
    // Use case: A logged in user sees the account home page with their email and their instance.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    test.get("/account/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<body")
                                    .contains("test@fusionauth.io")
                                    .contains("https://acme.fusionauth-free.cloud")
                                    .contains("Go to your instance"));
  }

  @Test
  public void loginRedirectsToFusionAuth() throws Exception {
    // Use case: The login path always starts a login at FusionAuth, even for a user that is already logged in.
    oidc.login("test@fusionauth.io", "password");
    test.get("/login")
        .assertStatus(302)
        .assertHeaderStartsWith("Location", "http://localhost:9017/oauth2/authorize");
  }

  @Test
  public void oidcRedirect() {
    // Use case: A user that is not logged in is sent to the login path, which sends them on to FusionAuth.
    test.get("/account/")
        .assertRedirect(302, "/login")
        .reset(ResetItem.Request)
        .get("/login")
        .assertStatus(302)
        .assertHeaderStartsWith("Location", "http://localhost:9017/oauth2/authorize");
  }

  @Test
  public void staticFiles() {
    // Use case: Static files are served without a login.
    test.get("/static/css/account.css")
        .assertStatus(200);
  }
}
