/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.relay;

import module java.base;
import module java.sql;
import module org.lattejava.fafc;
import module org.testng;

import java.sql.Connection;
import java.time.Duration;
import java.util.Optional;

import org.lattejava.fafc.tests.*;

import static org.testng.Assert.*;

/**
 * Reads the real view of the test database.
 */
@Test
public class DatabaseSendersTest extends BaseTest {
  private Instant now = Instant.parse("2026-12-14T10:00:00Z");

  @Test
  public void sender() throws SQLException {
    // Use case: The sender of a login is the address of its organization's cloud id. Only an instance that has been
    // given a relay password has a login, and it loses the login when its deletion starts.
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_SERVER);
    DatabaseSenders senders = senders(Duration.ZERO);

    // No password yet, so no login.
    assertEquals(senders.sender(deployment.durableId()), Optional.empty());

    assertTrue(db.initializeDeploymentSMTPPassword(organization.id(), "encrypted", "{SSHA256}hash"));
    assertEquals(senders.sender(deployment.durableId()), Optional.of("acme@mail.fusionauth-free.cloud"));
    assertEquals(senders.sender("nobody"), Optional.empty());

    db.updateDeploymentState(organization.id(), DeploymentState.DELETING);
    assertEquals(senders.sender(deployment.durableId()), Optional.empty());
  }

  @Test
  public void sender_kept() throws SQLException {
    // Use case: An answer is kept for a time, so that the database is not read for every message, and read again
    // after that. A login that does not exist is kept in the same way.
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.DONE);
    db.initializeDeploymentSMTPPassword(organization.id(), "encrypted", "{SSHA256}hash");
    DatabaseSenders senders = senders(Duration.ofSeconds(60));
    assertEquals(senders.sender(deployment.durableId()), Optional.of("acme@mail.fusionauth-free.cloud"));
    assertEquals(senders.sender("nobody"), Optional.empty());

    // The cloud id changes, and another instance gets the login that did not exist.
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("UPDATE organizations SET cloud_id = 'acme2' WHERE id = ?")) {
      s.setObject(1, organization.id());
      assertEquals(s.executeUpdate(), 1);
    }

    // The old answers are given until the time is up.
    now = now.plusSeconds(59);
    assertEquals(senders.sender(deployment.durableId()), Optional.of("acme@mail.fusionauth-free.cloud"));
    now = now.plusSeconds(1);
    assertEquals(senders.sender(deployment.durableId()), Optional.of("acme2@mail.fusionauth-free.cloud"));
  }

  @Test
  public void sender_unreachable() {
    // Use case: A database that cannot be reached is an error, not a missing login, so that the relay refuses the
    // message for now and not for good.
    DatabaseSenders senders = new DatabaseSenders("jdbc:postgresql://127.0.0.1:1/none?connectTimeout=2", "nobody", "none", Duration.ZERO, () -> now);
    IllegalStateException e = expectThrows(IllegalStateException.class, () -> senders.sender("acme"));
    assertEquals(e.getMessage(), "Unable to read the sender of the login [acme] from the account database");
  }

  private DatabaseSenders senders(Duration keep) {
    return new DatabaseSenders(main.config.get("db.url"), main.config.get("db.username"), main.config.get("db.password"), keep, () -> now);
  }
}
