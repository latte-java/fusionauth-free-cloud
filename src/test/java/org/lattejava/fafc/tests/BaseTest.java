/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module java.base;
import module java.sql;
import module org.lattejava.fafc;
import module org.lattejava.web;
import module org.testng;

import java.sql.Connection;
import java.sql.Statement;
import org.lattejava.fafc.Main;
import org.lattejava.fafc.model.Member;

import static org.testng.Assert.*;

public abstract class BaseTest {
  public static DatabaseService db;
  public static Main main;
  public static OIDCTestFixture oidc;
  public static WebTest test = new WebTest(8081);

  @AfterSuite
  public static void afterSuite() {
    main.close();
  }

  /**
   * Asserts that the errors hold exactly one error, and that it is the given field error.
   */
  public static void assertFieldError(Errors errors, String field, String code, String message) {
    assertEquals(errors.size(), 1, errors.toString());
    assertEquals(errors.fieldErrors.get(field), List.of(new org.lattejava.fafc.error.Error(code, message)), errors.toString());
  }

  /**
   * Asserts that the errors hold exactly one error, and that it is the given general error.
   */
  public static void assertGeneralError(Errors errors, String code, String message) {
    assertEquals(errors.size(), 1, errors.toString());
    assertEquals(errors.generalErrors, List.of(new org.lattejava.fafc.error.Error(code, message)), errors.toString());
  }

  @BeforeSuite
  public static void beforeSuite() {
    main = new Main(8081, true);
    main.main();
    db = Services.databaseService();
    oidc = new OIDCTestFixture(test, main.oidcConfig);
  }

  /**
   * Opens a raw connection to the test database, for checks and resets that the production API does not expose.
   */
  public static Connection connection() throws SQLException {
    return DriverManager.getConnection(main.config.get("db.url"), main.config.get("db.username"), main.config.get("db.password"));
  }

  /**
   * Creates an organization for the logged in user by submitting the form, then puts its deployment in the given
   * state. A null state removes the deployment.
   */
  public static Organization createOrganization(String cloudId, DeploymentState state) {
    test.withForm(Map.of("cloud_id", cloudId, "name", "Test Organization"))
        .post("/account/organizations/new")
        .assertRedirect(303, "/account/deployment/progress")
        .reset(ResetItem.Request);

    Organization organization = db.findOrganizationByCloudId(cloudId).orElseThrow();
    String sql = state == null ? "DELETE FROM deployments WHERE organization_id = ?" : "UPDATE deployments SET state = ? WHERE organization_id = ?";
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement(sql)) {
      int index = 1;
      if (state != null) {
        s.setString(index++, state.name());
      }

      s.setObject(index, organization.id());
      assertEquals(s.executeUpdate(), 1);
    } catch (SQLException e) {
      throw new IllegalStateException("Failed to set the deployment state", e);
    }

    return organization;
  }

  /**
   * Inserts a deployment directly, bypassing the services.
   */
  public static Deployment insertDeployment(Organization organization, DeploymentState state) {
    Deployment deployment = new Deployment(organization.id(), Instance.newDurableId(), state, Instant.ofEpochMilli(3_000L));
    db.insertDeployment(deployment);
    return deployment;
  }

  /**
   * Inserts a membership directly, bypassing the services.
   */
  public static Member insertMember(Organization organization, UUID userId, Role role, MembershipState state) {
    Instant joinedAt = state == MembershipState.ACTIVE ? Instant.ofEpochMilli(2_000L) : null;
    Member member = new Member(organization.id(), userId, role, state, null, Instant.ofEpochMilli(1_000L), joinedAt);
    db.insertMember(member);
    return member;
  }

  /**
   * Inserts an organization directly, bypassing the services.
   */
  public static Organization insertOrganization(String cloudId, String name) {
    Organization organization = new Organization(UUID.randomUUID(), cloudId, name, Instant.ofEpochMilli(1_000L));
    db.insertOrganization(organization);
    return organization;
  }

  /**
   * Logs in, which leaves the user logged in.
   *
   * @return The FusionAuth user UUID of the user.
   */
  public static UUID login(String email) throws Exception {
    Tokens tokens = oidc.login(email, "password");
    String claims = new String(Base64.getUrlDecoder().decode(tokens.accessToken().split("\\.")[1]), StandardCharsets.UTF_8);
    Matcher subject = Pattern.compile("\"sub\"\\s*:\\s*\"([0-9a-f-]{36})\"").matcher(claims);
    assertTrue(subject.find(), "The access token has no subject");
    return UUID.fromString(subject.group(1));
  }

  /**
   * Changes the role of every member of the organization, bypassing the services.
   */
  public static void setRole(Organization organization, Role role) {
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("UPDATE members SET role = ? WHERE organization_id = ?")) {
      s.setString(1, role.name());
      s.setObject(2, organization.id());
      s.executeUpdate();
    } catch (SQLException e) {
      throw new IllegalStateException("Failed to set the role", e);
    }
  }

  private static void resetDatabase() {
    // Wipe all rows, child tables first. DatabaseService intentionally exposes no bulk delete.
    try (Connection c = connection(); Statement s = c.createStatement()) {
      s.execute("DELETE FROM deployments");
      s.execute("DELETE FROM members");
      s.execute("DELETE FROM organizations");
    } catch (SQLException e) {
      throw new IllegalStateException("Failed to reset the test database", e);
    }
  }

  @AfterMethod
  public void afterMethod() {
    oidc.logout();
  }

  @BeforeMethod
  public void beforeMethod() {
    test.clearRequestState();
    resetDatabase();
  }
}
