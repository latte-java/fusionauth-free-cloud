/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.relay;

import module java.base;

/**
 * Runs the mail filter of the email relay, beside Postfix in the same pod. It listens on this machine only, so nothing
 * but that Postfix can reach it.
 *
 * <p>The settings are environment variables:
 *
 * <ul>
 *   <li>{@code RELAY_DB_URL}, {@code RELAY_DB_USERNAME} and {@code RELAY_DB_PASSWORD}: the account database and the
 *   role that reads the view {@code smtp_logins}.</li>
 *   <li>{@code RELAY_LIMIT_PER_MINUTE} and {@code RELAY_LIMIT_PER_DAY}: the most emails of one login that this pod
 *   lets through. With two pods, each is given half of the limit of a login.</li>
 *   <li>{@code RELAY_MILTER_PORT}: the port, 8891 unless set.</li>
 * </ul>
 */
public class MilterMain {
  public static final int DEFAULT_PORT = 8891;
  private static final System.Logger LOG = System.getLogger(MilterMain.class.getName());

  static void main() throws Exception {
    int port = integer("RELAY_MILTER_PORT", DEFAULT_PORT);
    RateLimiter limiter = new RateLimiter(integer("RELAY_LIMIT_PER_MINUTE", null), integer("RELAY_LIMIT_PER_DAY", null), InstantSource.system());
    Senders senders = new DatabaseSenders(required("RELAY_DB_URL"), required("RELAY_DB_USERNAME"), required("RELAY_DB_PASSWORD"),
        Duration.ofSeconds(60), InstantSource.system());

    Milter milter = new Milter(InetAddress.getLoopbackAddress(), port, senders, limiter);
    milter.start();
    LOG.log(System.Logger.Level.INFO, "The mail filter is listening on the local port [" + milter.port() + "]");
    new CountDownLatch(1).await();
  }

  private static int integer(String name, Integer defaultValue) {
    String value = System.getenv(name);
    if (value == null || value.isBlank()) {
      if (defaultValue == null) {
        throw new IllegalStateException("The environment variable [" + name + "] is not set");
      }

      return defaultValue;
    }

    try {
      return Integer.parseInt(value.trim());
    } catch (NumberFormatException e) {
      throw new IllegalStateException("The environment variable [" + name + "] is [" + value + "] and must be a whole number");
    }
  }

  private static String required(String name) {
    String value = System.getenv(name);
    if (value == null || value.isBlank()) {
      throw new IllegalStateException("The environment variable [" + name + "] is not set");
    }

    return value.trim();
  }
}
