/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.relay;

import module java.base;
import module java.sql;

import java.time.Duration;

/**
 * Reads the sender of each login from the view {@code smtp_logins} of the account database, and keeps each answer for
 * a short time. A login that does not exist is kept too, so that a client cannot make the relay query the database for
 * every message.
 */
public class DatabaseSenders implements Senders {
  private final Map<String, Cached> cache = new ConcurrentHashMap<>();
  private final InstantSource clock;
  private final Duration keep;
  private final String password;
  private final String url;
  private final String username;

  /**
   * @param url      The JDBC URL of the account database.
   * @param username The database role, which only needs to read the view.
   * @param password The role's password.
   * @param keep     How long an answer is kept.
   * @param clock    The time.
   */
  public DatabaseSenders(String url, String username, String password, Duration keep, InstantSource clock) {
    this.clock = clock;
    this.keep = keep;
    this.password = password;
    this.url = url;
    this.username = username;
  }

  @Override
  public Optional<String> sender(String login) {
    Instant now = clock.instant();
    Cached cached = cache.get(login);
    if (cached != null && now.isBefore(cached.until())) {
      return cached.sender();
    }

    Optional<String> sender = read(login);
    cache.put(login, new Cached(sender, now.plus(keep)));
    return sender;
  }

  // One connection for each read. The answers are kept, so reads are rare, and a connection is never held open.
  private Optional<String> read(String login) {
    try (Connection connection = DriverManager.getConnection(url, username, password);
         PreparedStatement statement = connection.prepareStatement("SELECT sender FROM smtp_logins WHERE username = ?")) {
      statement.setString(1, login);
      try (ResultSet results = statement.executeQuery()) {
        return results.next() ? Optional.of(results.getString(1)) : Optional.empty();
      }
    } catch (SQLException e) {
      throw new IllegalStateException("Unable to read the sender of the login [" + login + "] from the account database", e);
    }
  }

  private record Cached(Optional<String> sender, Instant until) {
  }
}
