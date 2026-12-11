/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.web;
import module org.testng;

import java.nio.file.Files;

import static org.testng.Assert.*;

@Test
public class MainTest extends BaseTest {
  @Test
  public void brochure() {
    // Use case: A visitor that is not logged in sees the brochure page at the root path. It says how long it takes to
    // get started, its buttons start a registration, its log in link leads to the account, and it may be indexed by
    // search engines.
    var string = new StringBodyAsserter();
    test.get("/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<title>FusionAuth Free Cloud - Your own FusionAuth, free in the cloud</title>")
                                    .contains(">Your own <b>FusionAuth</b>, free in the cloud.</h1>")
                                    .contains("It takes <b>under a minute</b> to get started.")
                                    .contains(">{your-name}.fusionauth-free.cloud</code>")
                                    .contains("href=\"/register\">Get started free</a>")
                                    .contains("href=\"/register\">Create my free instance")
                                    .doesNotContain("href=\"/account/\">Create my free instance")
                                    .doesNotContain("href=\"/account/\">Get started free")
                                    .contains("href=\"/account/\">Log in</a>")
                                    .contains("<link rel=\"stylesheet\" href=\"/static/css/app.css\">")
                                    .doesNotContain("noindex"));
  }

  @DataProvider
  public Object[][] openGraph() {
    BuildTimeView view = Services.timesheetService().buildTime();
    return new Object[][]{
        {"/", "home", "Your own FusionAuth, free in the cloud", "FusionAuth Free Cloud is your own hosted FusionAuth instance. It takes under a minute to get started. No servers to run, no credit card."},
        {"/build-time", "build-time", "FusionAuth Free Cloud was built in " + view.totalHours() + " hours", "The whole system took " + view.totalHours() + " hours over " + view.calendarDays() + " days, by the timesheet."},
        {"/costs", "costs", "What FusionAuth Free Cloud costs to run", "The fixed cost each month, the cost of each free customer, and a calculator to try your own numbers. All figures are estimates."}
    };
  }

  @Test(dataProvider = "openGraph")
  public void openGraph(String path, String image, String title, String description) throws Exception {
    // Use case: Each public page has the tags that show a link to it as a card, with the page and its picture at the
    // production domain, and the picture is served as a PNG of the size the tags state.
    var string = new StringBodyAsserter();
    test.get(path)
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<meta property=\"og:type\" content=\"website\">")
                                    .contains("<meta property=\"og:site_name\" content=\"FusionAuth Free Cloud\">")
                                    .contains("<meta property=\"og:title\" content=\"" + title + "\">")
                                    .contains("<meta property=\"og:description\" content=\"" + description + "\">")
                                    .contains("<meta property=\"og:url\" content=\"https://fusionauth-free.cloud" + path + "\">")
                                    .contains("<meta property=\"og:image\" content=\"https://fusionauth-free.cloud/static/images/og/" + image + ".png\">")
                                    .contains("<meta property=\"og:image:type\" content=\"image/png\">")
                                    .contains("<meta property=\"og:image:width\" content=\"1200\">")
                                    .contains("<meta property=\"og:image:height\" content=\"630\">")
                                    .contains("<meta property=\"og:image:alt\" content=\"" + title + "\">")
                                    .contains("<meta name=\"twitter:card\" content=\"summary_large_image\">"));

    // The picture the tags point at is served, and is as big as they say
    byte[] bytes = Files.readAllBytes(Path.of("web").resolve("static/images/og/" + image + ".png"));
    test.get("/static/images/og/" + image + ".png")
        .assertStatus(200)
        .assertHeader("Content-Type", "image/png");
    ByteBuffer header = ByteBuffer.wrap(bytes);
    assertEquals(header.getInt(16), 1200);
    assertEquals(header.getInt(20), 630);
  }

  @Test
  public void brochure_loggedIn() throws Exception {
    // Use case: A logged in user still sees the brochure page at the root path, not their account.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    test.get("/")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("free in the cloud.</h1>")
                                    .doesNotContain("test@fusionauth.io"));
  }

  @Test
  public void buildTime() {
    // Use case: The build time page is public, is kept out of search engines, and shows the totals of the timesheet
    // with no estimate to compare them with. The bars get their lengths from the script, since the content security
    // policy blocks a style in the page.
    BuildTimeView view = Services.timesheetService().buildTime();
    var string = new StringBodyAsserter();
    test.get("/build-time")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<title>Build time - FusionAuth Free Cloud</title>")
                                    .contains("<meta name=\"robots\" content=\"noindex\">")
                                    .contains("data-figure=\"total-hours\">" + view.totalHours() + "</p>")
                                    .contains("data-figure=\"people-hours\">" + view.peopleHours() + "</p>")
                                    .contains("data-figure=\"claude-hours\">" + view.claudeHours() + "</p>")
                                    .contains("data-figure=\"calendar-days\">" + view.calendarDays() + "</p>")
                                    .contains(">" + view.tasks().getFirst().label() + "</p>")
                                    .contains("data-bar-width=\"" + view.totals().getFirst().percent() + "\"")
                                    .doesNotContain("FusionAuth team")
                                    .doesNotContain("data-figure=\"hours-times\"")
                                    .contains("src=\"/static/js/BarChart-0.1.0.js\"")
                                    .doesNotContain("style=\""));
  }

  @Test
  public void costs() {
    // Use case: The cost model page is public, is kept out of search engines, and loads the script that works out
    // every figure on it.
    var string = new StringBodyAsserter();
    test.get("/costs")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("<title>Cost model - FusionAuth Free Cloud</title>")
                                    .contains("<meta name=\"robots\" content=\"noindex\">")
                                    .contains("data-widget=\"cost-model\"")
                                    .contains("src=\"/static/js/CostModel-0.1.0.js\""));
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
                                    .contains("<a href=\"https://home-test.fusionauth-free.cloud/admin/?idp_hint=9bc29c91-3a00-43f6-8ecf-1cf18d23fb78\" target=\"_blank\" rel=\"noopener\"")
                                    .contains("Go to your instance")
                                    .contains("<form method=\"post\" action=\"/account/deployment/repair-login\">")
                                    .doesNotContain("The login was repaired.")
                                    .doesNotContain("The login could not be repaired.")
                                    .contains("<form method=\"post\" action=\"/account/organizations/delete\" data-confirm=\"Delete the instance home-test.fusionauth-free.cloud? Everything stored in it is deleted and cannot be recovered.\">")
                                    .contains("Delete instance")
                                    .contains("<script src=\"/static/js/ConfirmSubmit-0.1.0.js\"></script>"));
  }

  @Test(dataProvider = "repairResults")
  public void home_repairResult(String result, String shown, String notShown) throws Exception {
    // Use case: After a repair of the login, the account home page says how it ended. Any other value says nothing.
    var string = new StringBodyAsserter();
    oidc.login("test@fusionauth.io", "password");
    createOrganization("home-test", DeploymentState.DONE);

    test.get("/account/?repair=" + result)
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains(shown).doesNotContain(notShown));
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
                                    .contains("/admin/?idp_hint=")
                                    .doesNotContain("/account/deployment/repair-login")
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
        .assertHeaderStartsWith("Location", "https://auth.fusionauth-free-cloud.test/oauth2/authorize");
  }

  @Test
  public void oidcRedirect() {
    // Use case: A user that is not logged in is sent to the login path, which sends them on to FusionAuth.
    test.get("/account/")
        .assertRedirect(302, "/login")
        .reset(ResetItem.Request)
        .get("/login")
        .assertStatus(302)
        .assertHeaderStartsWith("Location", "https://auth.fusionauth-free-cloud.test/oauth2/authorize");
  }

  @Test
  public void register() {
    // Use case: The registration path sends a visitor that is not logged in to the registration page at FusionAuth,
    // with the same request as a login and the cookie that the callback checks.
    test.get("/register")
        .assertStatus(302)
        .assertHeaderStartsWith("Location", "https://auth.fusionauth-free-cloud.test/oauth2/register?response_type=code&client_id=" + main.oidcConfig.clientId() + "&redirect_uri=http%3A%2F%2Flocalhost%3A8081%2Foidc%2Freturn&scope=openid+profile+email+offline_access&state=")
        .assertResponse(response -> {
          // The state in the request is the value of the cookie, and its hash is the PKCE challenge
          String location = response.headers().firstValue("Location").orElseThrow();
          String state = location.replaceAll(".*&state=([^&]+).*", "$1");
          assertTrue(response.headers().allValues("Set-Cookie").stream().anyMatch(cookie -> cookie.startsWith("oidc_state=" + state + ";")), response.headers().toString());
          assertTrue(location.matches(".*&code_challenge=[A-Za-z0-9_-]{43}&code_challenge_method=S256$"), location);
        });
  }

  @Test
  public void register_loggedIn() throws Exception {
    // Use case: The registration path sends a user that is already logged in to their account, not to FusionAuth.
    oidc.login("test@fusionauth.io", "password");
    test.get("/register")
        .assertRedirect(303, "/account/");
  }

  @Test
  public void robots() {
    // Use case: A crawler asks for the robots file and is told to stay away from the whole site.
    var string = new StringBodyAsserter();
    test.get("/robots.txt")
        .assertStatus(200)
        .assertHeaderStartsWith("Content-Type", "text/plain")
        .assertBodyAs(string, s -> s.equalTo("User-agent: *\nDisallow: /\n"));
  }

  @Test
  public void staticFiles() {
    // Use case: Static files are served without a login. The stylesheet is the built one, with the utility classes,
    // the brand background, and the icons that the pages use.
    var string = new StringBodyAsserter();
    test.get("/static/css/app.css")
        .assertStatus(200)
        .assertBodyAs(string, s -> s.contains("tailwindcss v")
                                    .contains(".bg-brand{")
                                    .contains(".shadow-panel{")
                                    .contains(".fa-cloud"));
  }

  @Test(dataProvider = "staticPaths")
  public void staticFiles_fonts(String path, boolean font) {
    // Use case: The FusionAuth theme loads the app's fonts from another site, so a font file says that any site may
    // load it. Other static files do not.
    test.get(path)
        .assertStatus(200)
        .assertResponse(response -> assertEquals(response.headers().firstValue("Access-Control-Allow-Origin").orElse(null), font ? "*" : null));
  }

  @DataProvider
  public Object[][] repairResults() {
    return new Object[][]{
        {"done", "The login was repaired.", "The login could not be repaired."},
        {"failed", "The login could not be repaired.", "The login was repaired."},
        {"other", "Repair login", "The login was repaired."},
        {"other", "Repair login", "The login could not be repaired."}
    };
  }

  @DataProvider
  public Object[][] staticPaths() {
    return new Object[][]{
        {"/static/fonts/Inter-Bold.woff2", true},
        {"/static/fonts/Inter-Medium.woff2", true},
        {"/static/fonts/Inter-Regular.woff2", true},
        {"/static/fonts/Inter-SemiBold.woff2", true},
        {"/static/webfonts/fa-solid-900.woff2", true},
        {"/static/css/app.css", false},
        {"/static/images/icon.svg", false}
    };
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
