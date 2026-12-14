/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.relay;

import module java.base;

/**
 * Counts the emails of each login to the relay, and says when a login has reached its limit for the minute or for the
 * UTC day. The counts are kept in memory, so they start again when the relay does, and each relay pod counts on its
 * own.
 */
public class RateLimiter {
  private final InstantSource clock;
  private final Map<String, Counts> counts = new ConcurrentHashMap<>();
  private final int perDay;
  private final int perMinute;

  /**
   * @param perMinute The most emails that one login may send in a minute.
   * @param perDay    The most emails that one login may send in a UTC day.
   * @param clock     The time.
   * @throws IllegalArgumentException If a limit is less than one.
   */
  public RateLimiter(int perMinute, int perDay, InstantSource clock) {
    if (perMinute < 1 || perDay < 1) {
      throw new IllegalArgumentException("The limits per minute [" + perMinute + "] and per day [" + perDay + "] must both be greater than zero");
    }

    this.clock = clock;
    this.perDay = perDay;
    this.perMinute = perMinute;
  }

  /**
   * Counts the emails against the login, unless they would take it over a limit.
   *
   * @param login  The login.
   * @param emails How many emails: one for each recipient of a message.
   * @return True if the emails were counted. False if they would take the login over a limit, and then none are.
   */
  public boolean allow(String login, int emails) {
    long seconds = clock.instant().getEpochSecond();
    long minute = seconds / 60;
    long day = seconds / 86_400;
    boolean[] allowed = new boolean[1];
    counts.compute(login, (key, last) -> {
      int inMinute = last != null && last.minute() == minute ? last.inMinute() : 0;
      int inDay = last != null && last.day() == day ? last.inDay() : 0;
      if (inMinute + emails > perMinute || inDay + emails > perDay) {
        return new Counts(minute, inMinute, day, inDay);
      }

      allowed[0] = true;
      return new Counts(minute, inMinute + emails, day, inDay + emails);
    });
    return allowed[0];
  }

  private record Counts(long minute, int inMinute, long day, int inDay) {
  }
}
