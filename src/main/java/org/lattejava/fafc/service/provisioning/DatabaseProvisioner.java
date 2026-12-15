/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module java.sql;
import module org.lattejava.fafc;
import module software.amazon.awssdk.services.secretsmanager;

import java.sql.Connection;
import java.sql.Statement;

import org.lattejava.fafc.service.provisioning.internal.DatabaseCredentialsJSON;
import org.postgresql.PGConnection;

/**
 * Creates the PostgreSQL database and role of an instance, over a direct connection as the admin user. The connection
 * is opened for one instance and then closed. No admin connection is kept open.
 */
public class DatabaseProvisioner {
  /**
   * Six connections for a running FusionAuth, and four spare for a replacement that starts during a rolling update.
   */
  public static final int CONNECTION_LIMIT = 10;
  private static final String URL_PREFIX = "jdbc:postgresql://";
  private final Supplier<DatabaseCredentials> adminCredentials;
  private final String adminURL;
  private final String instanceURL;

  /**
   * @param settings       The provisioning settings.
   * @param secretsManager Reads the admin login when the settings name a secret. RDS rotates that secret, so it is
   *                       read again for every instance.
   */
  public DatabaseProvisioner(ProvisioningSettings settings, SecretsManagerClient secretsManager) {
    if (!settings.databaseURL().startsWith(URL_PREFIX)) {
      throw new IllegalArgumentException("The admin database URL [" + settings.databaseURL() + "] must start with [" + URL_PREFIX + "]");
    }

    if (!settings.databaseInstanceURL().startsWith(URL_PREFIX)) {
      throw new IllegalArgumentException("The instance database URL [" + settings.databaseInstanceURL() + "] must start with [" + URL_PREFIX + "]");
    }

    this.adminURL = settings.databaseURL();
    this.instanceURL = settings.databaseInstanceURL();
    if (settings.databaseSecretARN() != null) {
      this.adminCredentials = () -> DatabaseCredentialsJSON.fromJSON(
          secretsManager.getSecretValue(request -> request.secretId(settings.databaseSecretARN())).secretString());
    } else {
      DatabaseCredentials fixed = new DatabaseCredentials(settings.databaseUsername(), settings.databasePassword());
      this.adminCredentials = () -> fixed;
    }
  }

  private static void execute(Connection connection, String sql) throws SQLException {
    try (Statement statement = connection.createStatement()) {
      statement.execute(sql);
    }
  }

  private static boolean exists(Connection connection, String sql, String name) throws SQLException {
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setString(1, name);
      try (ResultSet results = statement.executeQuery()) {
        return results.next();
      }
    }
  }

  private static String url(String url, Instance instance) {
    URI uri = URI.create(url.substring("jdbc:".length()));
    String query = uri.getRawQuery();
    return URL_PREFIX + uri.getRawAuthority() + "/" + instance.databaseName() + (query != null ? "?" + query : "");
  }

  /**
   * Creates the role and the database of the instance, and gives the role the password. Running it again for the same
   * instance creates nothing new and replaces the password.
   *
   * @param instance The instance.
   * @param password The password for the instance's role.
   * @throws ProvisioningException If the admin login cannot be read, or the database rejects a statement.
   */
  public void create(Instance instance, String password) {
    // The name is safe to put in a statement, because an Instance only holds lowercase letters and digits
    String name = instance.databaseName();
    String quoted = "\"" + name + "\"";

    DatabaseCredentials admin = admin();
    try (Connection connection = DriverManager.getConnection(adminURL, admin.username(), admin.password())) {
      if (!exists(connection, "SELECT 1 FROM pg_roles WHERE rolname = ?", name)) {
        execute(connection, "CREATE ROLE " + quoted + " LOGIN CONNECTION LIMIT " + CONNECTION_LIMIT);
      }

      // The driver hashes the password itself, so the password never appears in a statement or a server log
      connection.unwrap(PGConnection.class).alterUserPassword(name, password.toCharArray(), null);

      // An admin that is not a superuser, as on RDS, can only create a database for a role that it is a member of
      execute(connection, "GRANT " + quoted + " TO CURRENT_USER");

      if (!exists(connection, "SELECT 1 FROM pg_database WHERE datname = ?", name)) {
        execute(connection, "CREATE DATABASE " + quoted + " OWNER " + quoted);
      }

      // Without this, every role on the server could connect to the database
      execute(connection, "REVOKE CONNECT ON DATABASE " + quoted + " FROM PUBLIC");
    } catch (SQLException e) {
      throw new ProvisioningException("Unable to create the database [" + name + "]", e);
    }
  }

  /**
   * Deletes the database and the role of the instance, with everything stored in the database. Running it again for
   * the same instance does nothing.
   *
   * @param instance The instance.
   * @throws ProvisioningException If the admin login cannot be read, or the database rejects a statement.
   */
  public void drop(Instance instance) {
    // The name is safe to put in a statement, because an Instance only holds lowercase letters and digits
    String name = instance.databaseName();
    String quoted = "\"" + name + "\"";

    DatabaseCredentials admin = admin();
    try (Connection connection = DriverManager.getConnection(adminURL, admin.username(), admin.password())) {
      // FORCE closes any connection that is still open, such as one from a pod that has not stopped yet
      execute(connection, "DROP DATABASE IF EXISTS " + quoted + " WITH (FORCE)");
      execute(connection, "DROP ROLE IF EXISTS " + quoted);
    } catch (SQLException e) {
      throw new ProvisioningException("Unable to delete the database [" + name + "]", e);
    }
  }

  /**
   * Makes the instance's FusionAuth show First Time Setup, which Kickstart always marks as complete when it ends.
   * FusionAuth has no API for this, so the mark is changed in the instance's own database. FusionAuth only reads it
   * when it starts, so the pod must be started again after a change.
   * <p>
   * Kickstart marks First Time Setup as complete after its last request, so a change here also means that Kickstart
   * has finished. Running it again for the same instance changes nothing.
   *
   * @param instance The instance.
   * @return What was found, and whether it was changed.
   * @throws ProvisioningException If the admin login cannot be read, or the database rejects a statement.
   */
  public FirstTimeSetupResult showFirstTimeSetup(Instance instance) {
    DatabaseCredentials admin = admin();
    try (Connection connection = DriverManager.getConnection(url(adminURL, instance), admin.username(), admin.password())) {
      // FusionAuth creates its tables when it first starts
      if (!exists(connection, "SELECT 1 WHERE to_regclass(?) IS NOT NULL", "instance")) {
        return FirstTimeSetupResult.NOT_READY;
      }

      try (Statement statement = connection.createStatement()) {
        int changed = statement.executeUpdate("""
            UPDATE instance SET data = jsonb_set(data::jsonb, '{firstTimeSetup,complete}', 'false')::text
            WHERE setup_complete AND data::jsonb #>> '{firstTimeSetup,complete}' = 'true'""");
        if (changed > 0) {
          return FirstTimeSetupResult.CHANGED;
        }

        // Kickstart marks the setup as complete just before it marks First Time Setup
        try (ResultSet results = statement.executeQuery("SELECT 1 FROM instance WHERE setup_complete")) {
          return results.next() ? FirstTimeSetupResult.UNCHANGED : FirstTimeSetupResult.NOT_READY;
        }
      }
    } catch (SQLException e) {
      throw new ProvisioningException("Unable to show First Time Setup in the database [" + instance.databaseName() + "]", e);
    }
  }

  /**
   * @param instance The instance.
   * @return The JDBC URL that the instance uses for its database: the instance URL of the settings with the database
   *     name replaced.
   */
  public String url(Instance instance) {
    return url(instanceURL, instance);
  }

  private DatabaseCredentials admin() {
    try {
      return adminCredentials.get();
    } catch (RuntimeException e) {
      throw new ProvisioningException("Unable to read the admin database login", e);
    }
  }
}
