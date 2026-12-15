/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;
import module org.lattejava.web;

import org.lattejava.web.Configuration;

@SuppressWarnings("resource")
public class Main {
  public static final Path BASE_DIR = Path.of("web");
  public static final List<String> REQUIRED_CONFIG = List.of(
      "db.password", "db.url", "db.username",
      "fusionauth.clientId", "fusionauth.clientSecret", "fusionauth.issuer"
  );
  public final BrowserSettings browserSettings;
  public final Configuration config;
  public final OIDCConfig oidcConfig;
  public final int port;
  public final JTETemplates templates;
  public final Web web;
  private final OIDC<User> oidc;

  public Main() {
    this(8080, false);
  }

  public Main(int port, boolean test) {
    // The test settings come first so that a test run always uses the test database. A path that does not exist is
    // ignored.
    this.config = new Configuration(
        REQUIRED_CONFIG,
        test ? Path.of("src/test/resources/config.properties") : Path.of("non-existent"),
        Path.of(System.getProperty("user.home"), ".config", "latte", "fusionauth-free-cloud", "config.properties"),
        Path.of("src/main/resources/config.properties")
    );

    // OIDC setup
    this.oidcConfig = OIDCConfig.builder()
                                .issuer(config.get("fusionauth.issuer"))
                                .clientId(config.get("fusionauth.clientId"))
                                .clientSecret(config.get("fusionauth.clientSecret"))
                                .build();
    this.browserSettings = BrowserSettings.builder()
                                          .postLoginPage("/account/")
                                          .postLogoutPage("/")
                                          .build();
    this.oidc = OIDC.ssr(oidcConfig, browserSettings, UserService::toUser);

    this.templates = new JTETemplates(BASE_DIR.resolve("templates"), Path.of("build/jte-classes"));
    this.port = port;
    this.web = new Web();
  }

  public void close() {
    web.close();
    Services.shutdown();
  }

  public void main() {
    // Connects to the database and applies any pending migrations
    Services.initialize(config);

    BrochureController brochure = new BrochureController(templates);

    // The brochure, the robots file, the health check, and the static files are public. Everything under /account
    // needs a login.
    web.baseDir(BASE_DIR)
       .install(new FontCORS())
       .files("/static")
       .install(SecurityHeaders.defaults())
       .install(OIDC.sessionEndpoints(oidcConfig, browserSettings))
       .install(new RegistrationStart(oidcConfig, browserSettings))
       .get("/", brochure::index)
       .get("/build-time", brochure::buildTime)
       .get("/costs", brochure::costs)
       .get("/health", this::health)
       .get("/robots.txt", brochure::robots)
       .prefix("/account", account -> {
         AdminController admin = new AdminController(oidc, templates);
         DeploymentController deployment = new DeploymentController(oidc, templates);
         HomeController home = new HomeController(oidc, templates);
         OrganizationController organizations = new OrganizationController(oidc, templates);
         OrganizationSecurity organizationSecurity = new OrganizationSecurity(oidc);

         // A user must have an organization to see anything but the form that creates one, and the organization's
         // instance must be deployed for anything but the deployment progress. The admin pages need the admin role
         // and no organization.
         account.install(oidc.authenticated())
                .get("/", home::home, organizationSecurity.deployed())
                .prefix("/admin", adminRoute ->
                    adminRoute.install(oidc.authorized((_, jwt) -> UserService.isAdmin(jwt)))
                              .prefix("/deployments", deploymentsRoute ->
                                  deploymentsRoute.get("/", admin::deployments)
                                                  .post("/{cloudId}/delete", admin::delete)))
                .prefix("/deployment", deploymentRoute ->
                    deploymentRoute.install(organizationSecurity)
                                   .get("/progress", deployment::progress)
                                   .post("/repair-login", deployment::repairLogin, organizationSecurity.deployed())
                                   .get("/status", deployment::status))
                .prefix("/organizations", organizationsRoute ->
                    organizationsRoute.post("/delete", organizations::delete, organizationSecurity.deployed())
                                      .get("/new", organizations::newForm)
                                      .post("/new", organizations::create));
       })
       .start(port);
  }

  private void health(HTTPRequest req, HTTPResponse res) throws IOException {
    res.setStatus(200);
    res.setHeader("Content-Type", "text/plain");
    res.getWriter().write("OK");
  }
}
