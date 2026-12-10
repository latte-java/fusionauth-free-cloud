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
public class AdminControllerTest extends BaseTest {
  @Test
  public void deployments() throws Exception {
    // Use case: An admin, who needs no organization, sees every deployment that is done, ordered by cloud id, and none
    // that is still being created or deleted. The app under test has provisioning off, so each is shown as not checked.
    Organization zebra = insertOrganization("zebra", "Zebra Corp");
    Deployment zebraDeployment = insertDeployment(zebra, DeploymentState.DONE);
    Organization apple = insertOrganization("apple", "Apple <b>Pie</b>");
    Deployment appleDeployment = insertDeployment(apple, DeploymentState.DONE);
    insertDeployment(insertOrganization("creating", "Creating"), DeploymentState.STARTING_FUSIONAUTH);
    insertDeployment(insertOrganization("deleting", "Deleting"), DeploymentState.DELETING);
    insertOrganization("none", "No deployment");

    var string = new StringBodyAsserter();
    oidc.login("admin@fusionauth.io", "password");
    test.get("/account/admin/deployments/")
        .assertStatus(200)
        .assertHeader("Cache-Control", "no-store")
        .assertBodyAs(string, s -> s.contains("<title>Deployments - FusionAuth Free Cloud</title>")
                                    .contains("admin@fusionauth.io")
                                    .contains("data-figure=\"total\">2</dd>")
                                    .contains("data-figure=\"running\">0</dd>")
                                    .contains("data-figure=\"not-ready\">0</dd>")
                                    .contains("data-figure=\"missing\">0</dd>")
                                    .contains("data-notice=\"not-checked\"")
                                    .matches("(?s).*<tr data-host=\"apple.fusionauth-free.cloud\" data-cluster=\"UNKNOWN\">.*<tr data-host=\"zebra.fusionauth-free.cloud\" data-cluster=\"UNKNOWN\">.*")
                                    .contains("<a href=\"https://apple.fusionauth-free.cloud\"")
                                    .contains("Apple &lt;b&gt;Pie&lt;/b&gt;")
                                    .contains(">fa-" + appleDeployment.durableId() + "</td>")
                                    .contains(">fa-" + zebraDeployment.durableId() + "</td>")
                                    .contains(">Jan 1, 1970 00:00 UTC</td>")
                                    .contains("Not checked</span>")
                                    .contains("<span class=\"text-gray-400\">Unknown</span>")
                                    .doesNotContain("mailto:")
                                    .contains("href=\"/account/admin/deployments/\"")
                                    .doesNotContain("creating.fusionauth-free.cloud")
                                    .doesNotContain("deleting.fusionauth-free.cloud")
                                    .doesNotContain("none.fusionauth-free.cloud"));
  }

  @Test(dataProvider = "organizationPaths")
  public void noOrganization(String path) throws Exception {
    // Use case: An admin without an organization is sent to the admin pages from every page that needs one, not to the
    // form that creates one. The form is still there for an admin who wants an instance.
    var string = new StringBodyAsserter();
    oidc.login("admin@fusionauth.io", "password");
    test.get(path)
        .assertRedirect(303, "/account/admin/deployments/")
        .reset(ResetItem.Request)
        .get("/account/organizations/new")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("action=\"/account/organizations/new\""));
  }

  @Test
  public void organization() throws Exception {
    // Use case: An admin with an organization sees their account home like any other user, with the link to the admin
    // pages.
    var string = new StringBodyAsserter();
    oidc.login("admin@fusionauth.io", "password");
    createOrganization("admin-test", DeploymentState.DONE);

    test.get("/account/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("https://admin-test.fusionauth-free.cloud")
                                    .contains("href=\"/account/admin/deployments/\""));
  }

  @DataProvider
  public Object[][] organizationPaths() {
    return new Object[][]{
        {"/account/"},
        {"/account/deployment/progress"},
        {"/account/deployment/status"}
    };
  }

  @Test
  public void deployments_members() throws Exception {
    // Use case: Each deployment shows the emails of its organization's members, read from FusionAuth and sorted,
    // whatever their role or state. A member that FusionAuth does not know is left out, and no organization shows the
    // members of another.
    UUID adminId = login("admin@fusionauth.io");
    oidc.logout();
    login("test@fusionauth.io");
    Organization both = createOrganization("both-test", DeploymentState.DONE);
    insertMember(both, adminId, Role.CONTRIBUTOR, MembershipState.PENDING);
    insertMember(both, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);
    oidc.logout();

    Organization one = insertOrganization("one-test", "One");
    insertDeployment(one, DeploymentState.DONE);
    insertMember(one, adminId, Role.OWNER, MembershipState.ACTIVE);
    Organization gone = insertOrganization("gone-test", "Gone");
    insertDeployment(gone, DeploymentState.DONE);
    insertMember(gone, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    String admin = Pattern.quote("<li><a href=\"mailto:admin@fusionauth.io\" class=\"hover:text-indigo-700\">admin@fusionauth.io</a></li>");
    String user = Pattern.quote("<li><a href=\"mailto:test@fusionauth.io\" class=\"hover:text-indigo-700\">test@fusionauth.io</a></li>");
    String cell = "<td [^>]*data-cell=\"members\">\\s*";
    var string = new StringBodyAsserter();
    oidc.login("admin@fusionauth.io", "password");
    test.get("/account/admin/deployments/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.matches("(?s).*<tr data-host=\"both-test\\.[^>]*>(?:(?!</tr>).)*" + cell + "<ul>\\s*" + admin + "\\s*" + user + "\\s*</ul>\\s*</td>.*")
                                    .matches("(?s).*<tr data-host=\"gone-test\\.[^>]*>(?:(?!</tr>).)*" + cell + "<span class=\"text-gray-400\">Unknown</span>\\s*</td>.*")
                                    .matches("(?s).*<tr data-host=\"one-test\\.[^>]*>(?:(?!</tr>).)*" + cell + "<ul>\\s*" + admin + "\\s*</ul>\\s*</td>.*"));
  }

  @Test
  public void deployments_none() throws Exception {
    // Use case: With no deployment that is done, the admin sees an empty list and no warning.
    var string = new StringBodyAsserter();
    oidc.login("admin@fusionauth.io", "password");
    test.get("/account/admin/deployments/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("data-figure=\"total\">0</dd>")
                                    .contains("There are no active deployments.")
                                    .doesNotContain("<table")
                                    .doesNotContain("data-notice=\"not-checked\""));
  }

  @Test
  public void deployments_notAdmin() throws Exception {
    // Use case: A user without the admin role is refused, sees none of the deployments, and has no link to the page
    // on their account home.
    var string = new StringBodyAsserter();
    insertDeployment(insertOrganization("other-test", "Other"), DeploymentState.DONE);
    oidc.login("test@fusionauth.io", "password");
    createOrganization("home-test", DeploymentState.DONE);

    test.get("/account/admin/deployments/")
        .assertStatus(403)
        .assertBodyAs(string, s -> s.doesNotContain("other-test")
                                    .doesNotContain("home-test"))
        .reset(ResetItem.Request)
        .get("/account/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.doesNotContain("/account/admin/"));
  }

  @Test
  public void deployments_notLoggedIn() {
    // Use case: The admin pages need a login. A request without one is sent to the login path.
    test.get("/account/admin/deployments/")
        .assertRedirect(302, "/login");
  }
}
