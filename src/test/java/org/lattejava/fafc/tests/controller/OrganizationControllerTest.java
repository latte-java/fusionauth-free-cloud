/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.controller;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.web;
import module org.testng;

import org.lattejava.fafc.model.Member;
import org.lattejava.fafc.tests.*;

import static org.testng.Assert.*;

@Test
public class OrganizationControllerTest extends BaseTest {
  @Test
  public void create() throws Exception {
    // Use case: Submitting the form creates the organization with the user as its owner, starts its deployment, and
    // sends the user to the deployment progress page.
    oidc.login("test@fusionauth.io", "password");
    test.withForm(Map.of("cloud_id", " Acme-1 ", "name", " Acme, Inc. "))
        .post("/account/organizations/new")
        .assertRedirect(303, "/account/deployment/progress");

    // The organization is stored with normalized values.
    Organization organization = db.findOrganizationByCloudId("acme-1").orElseThrow();
    assertEquals(organization.name(), "Acme, Inc.");

    // The user is the only member, and is an active owner.
    List<Member> members = db.listMembers(organization.id());
    assertEquals(members.size(), 1);
    assertEquals(members.getFirst().role(), Role.OWNER);
    assertEquals(members.getFirst().state(), MembershipState.ACTIVE);
    assertEquals(db.listOrganizationsForUser(members.getFirst().userId()), List.of(organization));

    // The deployment is on its first step.
    assertEquals(db.findDeployment(organization.id()).orElseThrow().state(), DeploymentState.CREATING_DATABASE);
  }

  @Test
  public void create_hasOrganization() throws Exception {
    // Use case: A user that already has an organization cannot create a second one. They are sent to the account home
    // page and nothing is stored.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("first", DeploymentState.DONE);

    test.withForm(Map.of("cloud_id", "second", "name", "Second"))
        .post("/account/organizations/new")
        .assertRedirect(303, "/account/");

    assertTrue(db.findOrganizationByCloudId("second").isEmpty());
  }

  @Test(dataProvider = "invalidForms")
  public void create_invalid(Map<String, String> form, String message, String nameValue, String cloudIdValue) throws Exception {
    // Use case: A form that fails validation is shown again with the error and the values the user entered, and
    // nothing is stored.
    insertOrganization("taken", "Taken");
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");

    test.withForm(form)
        .post("/account/organizations/new")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("data-field-error>" + message + "</p>")
                                    .contains("aria-invalid=\"true\"")
                                    .contains("name=\"name\" value=\"" + nameValue + "\"")
                                    .contains("name=\"cloud_id\" value=\"" + cloudIdValue + "\""));

    // Only the organization that existed before the request is stored, and it has no deployment.
    try (var c = connection(); var s = c.createStatement(); var rs = s.executeQuery("SELECT (SELECT COUNT(*) FROM organizations) + (SELECT COUNT(*) FROM deployments)")) {
      assertTrue(rs.next());
      assertEquals(rs.getInt(1), 1);
    }
  }

  @Test
  public void create_notLoggedIn() {
    // Use case: A request without a login cannot create an organization. It is sent to the login path.
    test.withForm(Map.of("cloud_id", "anonymous", "name", "Anonymous"))
        .post("/account/organizations/new")
        .assertRedirect(302, "/login");

    assertTrue(db.findOrganizationByCloudId("anonymous").isEmpty());
  }

  @Test
  public void delete() throws Exception {
    // Use case: An owner deletes their organization from the account home page. With provisioning off there is no
    // instance to delete, so the organization is gone at once and the user is sent on to create a new one.
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("delete-test", DeploymentState.DONE);
    Organization other = insertOrganization("other", "Other");
    insertDeployment(other, DeploymentState.DONE);

    test.post("/account/organizations/delete")
        .assertRedirect(303, "/account/")
        .reset(ResetItem.Request);

    // The organization, its members, and its deployment are gone. Another organization is untouched.
    assertTrue(db.findOrganization(organization.id()).isEmpty());
    assertTrue(db.listMembers(organization.id()).isEmpty());
    assertTrue(db.findDeployment(organization.id()).isEmpty());
    assertTrue(db.findDeployment(other.id()).isPresent());

    test.get("/account/")
        .assertRedirect(303, "/account/organizations/new");
  }

  @Test
  public void delete_noOrganization() throws Exception {
    // Use case: A user without an organization has nothing to delete, and is sent to the form that creates one.
    oidc.login("test@fusionauth.io", "password");
    Organization other = insertOrganization("other", "Other");

    test.post("/account/organizations/delete")
        .assertRedirect(303, "/account/organizations/new");

    assertTrue(db.findOrganization(other.id()).isPresent());
  }

  @Test(dataProvider = "unfinishedStates")
  public void delete_notDeployed(DeploymentState state) throws Exception {
    // Use case: An organization whose instance is still being created, or is already being deleted, cannot be
    // deleted. The user is sent to the progress page and nothing changes.
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("delete-test", state);

    test.post("/account/organizations/delete")
        .assertRedirect(303, "/account/deployment/progress");

    assertTrue(db.findOrganization(organization.id()).isPresent());
    assertEquals(db.findDeployment(organization.id()).orElseThrow().state(), state);
  }

  @Test
  public void delete_notLoggedIn() {
    // Use case: A request without a login cannot delete anything. It is sent to the login path.
    Organization organization = insertOrganization("delete-test", "Delete Test");
    insertDeployment(organization, DeploymentState.DONE);

    test.post("/account/organizations/delete")
        .assertRedirect(302, "/login");

    assertTrue(db.findOrganization(organization.id()).isPresent());
  }

  @Test(dataProvider = "notOwners")
  public void delete_notOwner(Role role, MembershipState state) throws Exception {
    // Use case: Only an owner that has accepted the membership may delete the organization. Anyone else is refused
    // and nothing changes.
    oidc.login("test@fusionauth.io", "password");
    Organization organization = createOrganization("delete-test", DeploymentState.DONE);
    try (var c = connection(); var s = c.prepareStatement("UPDATE members SET role = ?, state = ? WHERE organization_id = ?")) {
      s.setString(1, role.name());
      s.setString(2, state.name());
      s.setObject(3, organization.id());
      assertEquals(s.executeUpdate(), 1);
    }

    test.post("/account/organizations/delete")
        .assertStatus(403);

    assertTrue(db.findOrganization(organization.id()).isPresent());
    assertEquals(db.findDeployment(organization.id()).orElseThrow().state(), DeploymentState.DONE);
  }

  @DataProvider
  public Object[][] invalidForms() {
    return new Object[][]{
        // Missing and blank fields
        {Map.of("ignored", "value"), "A name is required.", "", ""},
        {Map.of("cloud_id", "acme"), "A name is required.", "", "acme"},
        {Map.of("name", "Acme"), "A cloud id is required.", "Acme", ""},
        {Map.of("cloud_id", "  ", "name", "Acme"), "A cloud id is required.", "Acme", ""},

        // Cloud id rules, with the cloud id shown as it was normalized
        {Map.of("cloud_id", "AB", "name", "Acme"), "The cloud id is [2] characters long. Cloud ids must be [3] characters or more.", "Acme", "ab"},
        {Map.of("cloud_id", "acme_inc", "name", "Acme"), "The cloud id [acme_inc] is not valid. Use lowercase letters, numbers, and hyphens only.", "Acme", "acme_inc"},
        {Map.of("cloud_id", "durable", "name", "Acme"), "The cloud id [durable] is reserved.", "Acme", "durable"},
        {Map.of("cloud_id", "Taken", "name", "Acme"), "The cloud id [taken] is already taken.", "Acme", "taken"}
    };
  }

  @DataProvider
  public Object[][] notOwners() {
    return new Object[][]{
        {Role.CONTRIBUTOR, MembershipState.ACTIVE},
        {Role.CONTRIBUTOR, MembershipState.PENDING},
        {Role.OWNER, MembershipState.PENDING}
    };
  }

  @DataProvider
  public Object[][] unfinishedStates() {
    return new Object[][]{
        {DeploymentState.CREATING_DATABASE},
        {DeploymentState.CREATING_SERVER},
        {DeploymentState.STARTING_FUSIONAUTH},
        {DeploymentState.CONFIGURING_DNS},
        {DeploymentState.DELETING}
    };
  }

  @Test
  public void newForm() throws Exception {
    // Use case: A logged in user without an organization sees an empty form that names them and posts back to the
    // same path.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");

    test.get("/account/organizations/new")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("test@fusionauth.io")
                                    .contains("<form method=\"post\" action=\"/account/organizations/new\"")
                                    .contains("name=\"name\" value=\"\"")
                                    .contains("name=\"cloud_id\" value=\"\"")
                                    .contains(".fusionauth-free.cloud")
                                    .doesNotContain("data-field-error")
                                    .doesNotContain("aria-invalid=\"true\""));
  }

  @Test
  public void newForm_escapesValues() throws Exception {
    // Use case: A value that holds HTML is shown back to the user as text, not as markup.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");

    test.withForm(Map.of("cloud_id", "\"><script>alert(1)</script>", "name", "<b>Acme</b>"))
        .post("/account/organizations/new")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.doesNotContain("<script>alert(1)</script>")
                                    .doesNotContain("<b>Acme</b>"));
  }

  @Test
  public void newForm_hasOrganization() throws Exception {
    // Use case: A user that already has an organization is sent to the account home page instead of the form.
    oidc.login("test@fusionauth.io", "password");
    createOrganization("first", DeploymentState.DONE);

    test.get("/account/organizations/new")
        .assertRedirect(303, "/account/");
  }

  @Test
  public void newForm_layout() throws Exception {
    // Use case: The form is the second setup step. It is shown in the split layout with the first step finished, and
    // every file the layout loads is served.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");

    // The page has the branding panel and the steps.
    test.get("/account/organizations/new")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("data-fafc-context=\"setup\"")
                                    .contains("aria-label=\"FusionAuth Free Cloud\">")
                                    .contains(">{your-name}.fusionauth-free.cloud</code>")
                                    .contains("<li data-step=\"account\" data-state=\"done\" class=")
                                    .contains("<li data-step=\"cloud-id\" data-state=\"active\" aria-current=\"step\" class=")
                                    .contains("<li data-step=\"instance\" data-state=\"pending\" class=")
                                    .contains(">Create your organization</h1>")
                                    .contains("<link rel=\"stylesheet\" href=\"/static/css/app.css\">")
                                    .contains("<script src=\"/static/js/LayoutFlip-0.1.0.js\"></script>")
                                    .contains("<button type=\"button\" id=\"fafc-flip-button\""));

    // The files of the layout are served.
    for (String file : List.of("css/app.css", "images/fusionauth-io/cloud-hero.png", "images/fusionauth-io/logo-white-orange.svg",
        "images/fusionauth-io/rotating-pattern.svg", "js/LayoutFlip-0.1.0.js")) {
      test.get("/static/" + file)
          .assertStatus(200);
    }
  }

  @Test
  public void newForm_notLoggedIn() {
    // Use case: The form needs a login. A request without one is sent to the login path.
    test.get("/account/organizations/new")
        .assertRedirect(302, "/login");
  }
}
