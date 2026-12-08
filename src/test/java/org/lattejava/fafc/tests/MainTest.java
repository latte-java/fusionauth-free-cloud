/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module java.base;
import module org.lattejava.fafc;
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
    // Use case: A logged in user whose instance is deployed sees the account home page with their email, the address
    // of their instance, and the day it was created.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("home-test", DeploymentState.DONE);
    String created = DateTimeFormatter.ofPattern("MMMM d, yyyy", Locale.US).format(organization.createdAt().atOffset(ZoneOffset.UTC));

    test.get("/account/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<body")
                                    .contains("test@fusionauth.io")
                                    .contains("https://home-test.fusionauth-free.cloud")
                                    .contains(created)
                                    .contains("Go to your instance")
                                    .contains("<form method=\"post\" action=\"/account/organizations/delete\" data-confirm=\"Delete the instance home-test.fusionauth-free.cloud? Everything stored in it is deleted and cannot be recovered.\">")
                                    .contains("Delete instance")
                                    .contains("<script src=\"/static/js/ConfirmSubmit-0.1.0.js\"></script>"));
  }

  @Test
  public void home_notOwner() throws Exception {
    // Use case: A member that is not an owner sees the account home page without the button that deletes the
    // instance.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("home-test", DeploymentState.DONE);
    setRole(organization, Role.CONTRIBUTOR);

    test.get("/account/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("Go to your instance")
                                    .doesNotContain("/account/organizations/delete")
                                    .doesNotContain("Delete instance"));
  }

  @Test
  public void home_noOrganization() throws Exception {
    // Use case: A logged in user that belongs to no organization is sent to the form that creates one.
    oidc.login("test@fusionauth.io", "password");
    test.get("/account/")
        .assertRedirect(303, "/account/organizations/new");
  }

  @Test(dataProvider = "unfinishedStates")
  public void home_notDeployed(DeploymentState state) throws Exception {
    // Use case: A user whose instance is not deployed yet, or has no deployment at all, is sent to the deployment
    // progress page.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("home-test", state);

    test.get("/account/")
        .assertRedirect(303, "/account/deployment/progress");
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

  @DataProvider
  public Object[][] unfinishedStates() {
    return new Object[][]{
        {null},
        {DeploymentState.CREATING_DATABASE},
        {DeploymentState.CREATING_SERVER},
        {DeploymentState.STARTING_FUSIONAUTH},
        {DeploymentState.CONFIGURING_DNS},
        {DeploymentState.DELETING}
    };
  }
}
