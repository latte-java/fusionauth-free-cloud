/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.controller;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.web;
import module org.testng;

import org.lattejava.fafc.tests.*;

@Test
public class DeploymentControllerTest extends BaseTest {
  private static final List<String> LABELS = List.of(
      "Creating your isolated database",
      "Creating your isolated server",
      "Starting up FusionAuth",
      "Setting up your DNS names",
      "Done!"
  );
  private static final Map<String, String> MARKUP = Map.of(
      "active", "<li class=\"is-active\" data-state=\"{{state}}\"><i class=\"far fa-fw fa-circle-notch fa-spin\"></i> <span>{{label}}</span></li>",
      "done", "<li class=\"is-done\" data-state=\"{{state}}\"><i class=\"fas fa-fw fa-circle-check\"></i> <span>{{label}}</span></li>",
      "pending", "<li class=\"is-pending\" data-state=\"{{state}}\"><i class=\"far fa-fw fa-circle\"></i> <span>{{label}}</span></li>"
  );

  @Test(dataProvider = "progressSteps")
  public void progress(DeploymentState state, List<String> statuses) throws Exception {
    // Use case: The progress page is the last setup step, shown in the split layout with the earlier steps finished.
    // It names the instance and lists every step of the deployment in order. Steps before the current one are done,
    // the current one is active, and the rest are pending. A missing deployment is shown as the first step.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    createOrganization("progress-test", state);

    // Build the list items that the page must hold, in order
    List<DeploymentState> steps = DeploymentState.CREATION_STEPS;
    StringBuilder expected = new StringBuilder();
    for (int i = 0; i < steps.size(); i++) {
      String item = MARKUP.get(statuses.get(i)).replace("{{state}}", steps.get(i).name()).replace("{{label}}", LABELS.get(i));
      expected.append(i == 0 ? "" : "\\s*").append(Pattern.quote(item));
    }

    test.get("/account/deployment/progress")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("data-fafc-context=\"setup\"")
                                    .contains("<li data-step=\"account\" data-state=\"done\" class=")
                                    .contains("<li data-step=\"cloud-id\" data-state=\"done\" class=")
                                    .contains("<li data-step=\"instance\" data-state=\"active\" aria-current=\"step\" class=")
                                    .contains(">Creating your instance</h1>")
                                    .contains("<script src=\"/static/js/DeploymentProgress-0.1.0.js\"></script>")
                                    .contains(">progress-test.fusionauth-free.cloud</b>")
                                    .contains("data-status-url=\"/account/deployment/status\"")
                                    .contains("data-done-url=\"/account/\"")
                                    .matches("(?s).*" + expected + ".*"));
  }

  @DataProvider
  public Object[][] progressSteps() {
    return new Object[][]{
        {null, List.of("active", "pending", "pending", "pending", "pending")},
        {DeploymentState.CREATING_DATABASE, List.of("active", "pending", "pending", "pending", "pending")},
        {DeploymentState.CREATING_SERVER, List.of("done", "active", "pending", "pending", "pending")},
        {DeploymentState.STARTING_FUSIONAUTH, List.of("done", "done", "active", "pending", "pending")},
        {DeploymentState.CONFIGURING_DNS, List.of("done", "done", "done", "active", "pending")}
    };
  }

  @Test
  public void progress_deleting() throws Exception {
    // Use case: While an instance is being deleted, the progress page names it and says so. It shows no steps of
    // creating an instance or of the setup, and keeps polling the status.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    createOrganization("progress-test", DeploymentState.DELETING);

    test.get("/account/deployment/progress")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<title>Deleting your instance - FusionAuth Free Cloud</title>")
                                    .contains("progress-test.fusionauth-free.cloud")
                                    .contains("data-status-url=\"/account/deployment/status\"")
                                    .contains("<li class=\"is-active\"><i class=\"far fa-fw fa-circle-notch fa-spin\"></i> <span>Deleting your instance</span></li>")
                                    .doesNotContain("data-fafc-context=\"setup\"")
                                    .doesNotContain("data-state=")
                                    .doesNotContain("Creating your"));
  }

  @Test
  public void progress_done() throws Exception {
    // Use case: Once the deployment is done there is no progress to show, so the user is sent to the account home page.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("progress-test", DeploymentState.DONE);

    test.get("/account/deployment/progress")
        .assertRedirect(303, "/account/");
  }

  @Test(dataProvider = "paths")
  public void progress_noOrganization(String path) throws Exception {
    // Use case: A user without an organization has no deployment, so they are sent to the form that creates one.
    oidc.login("test@fusionauth.io", "password");
    test.get(path)
        .assertRedirect(303, "/account/organizations/new");
  }

  @Test(dataProvider = "paths")
  public void progress_notLoggedIn(String path) {
    // Use case: The deployment paths need a login. A request without one is sent to the login path.
    test.get(path)
        .assertRedirect(302, "/login");
  }

  @Test
  public void progress_otherOrganization() throws Exception {
    // Use case: A user only ever sees the deployment of their own organization, never another organization's.
    var string = new StringBodyAsserter();
    Organization other = insertOrganization("other-test", "Other");
    insertDeployment(other, DeploymentState.STARTING_FUSIONAUTH);
    oidc.login("test@fusionauth.io", "password");
    createOrganization("progress-test", DeploymentState.CREATING_DATABASE);

    test.get("/account/deployment/progress")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("progress-test.fusionauth-free.cloud")
                                    .doesNotContain("other-test"));
    test.get("/account/deployment/status")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.equalTo("""
            {"state":"CREATING_DATABASE"}"""));
  }

  @DataProvider
  public Object[][] paths() {
    return new Object[][]{
        {"/account/deployment/progress"},
        {"/account/deployment/status"}
    };
  }

  @Test
  public void repairLogin() throws Exception {
    // Use case: An owner repairs the login of their instance and is sent back to the account home page, which says
    // that it is done. With provisioning off there is no instance to repair.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("repair-test", DeploymentState.DONE);

    test.post("/account/deployment/repair-login")
        .assertRedirect(303, "/account/?repair=done");
  }

  @Test(dataProvider = "repairUnfinishedStates")
  public void repairLogin_notDeployed(DeploymentState state) throws Exception {
    // Use case: An instance that is still being created, or is being deleted, has no login to repair. The user is
    // sent to the progress page.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("repair-test", state);

    test.post("/account/deployment/repair-login")
        .assertRedirect(303, "/account/deployment/progress");
  }

  @Test
  public void repairLogin_notLoggedIn() {
    // Use case: A request without a login cannot repair anything. It is sent to the login path.
    Organization organization = insertOrganization("repair-test", "Repair Test");
    insertDeployment(organization, DeploymentState.DONE);

    test.post("/account/deployment/repair-login")
        .assertRedirect(302, "/login");
  }

  @Test
  public void repairLogin_notOwner() throws Exception {
    // Use case: A member who is not an owner may not repair the login, and gets a forbidden response.
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("repair-test", DeploymentState.DONE);
    setRole(organization, Role.CONTRIBUTOR);

    test.post("/account/deployment/repair-login")
        .assertStatus(403);
  }

  @DataProvider
  public Object[][] repairUnfinishedStates() {
    return new Object[][]{
        {DeploymentState.CREATING_DATABASE},
        {DeploymentState.CONFIGURING_DNS},
        {DeploymentState.DELETING}
    };
  }

  @Test(dataProvider = "statusStates")
  public void status(DeploymentState state, String expected) throws Exception {
    // Use case: The status is the current step of the user's deployment as JSON that is never cached. A missing
    // deployment reports the first step.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    createOrganization("status-test", state);

    test.get("/account/deployment/status")
        .assertStatus(200)
        .assertHeader("Content-Type", "application/json")
        .assertHeader("Cache-Control", "no-store")
        .assertBodyAs(string, s -> s.equalTo("""
            {"state":"{{state}}"}""".replace("{{state}}", expected)));
  }

  @DataProvider
  public Object[][] statusStates() {
    return new Object[][]{
        {null, "CREATING_DATABASE"},
        {DeploymentState.CREATING_DATABASE, "CREATING_DATABASE"},
        {DeploymentState.CREATING_SERVER, "CREATING_SERVER"},
        {DeploymentState.STARTING_FUSIONAUTH, "STARTING_FUSIONAUTH"},
        {DeploymentState.CONFIGURING_DNS, "CONFIGURING_DNS"},
        {DeploymentState.DONE, "DONE"},
        {DeploymentState.DELETING, "DELETING"}
    };
  }
}
