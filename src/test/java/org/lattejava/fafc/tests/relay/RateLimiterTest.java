/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.relay;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import static org.testng.Assert.*;

@Test
public class RateLimiterTest {
  private Instant now;

  @BeforeMethod
  public void beforeMethod() {
    now = Instant.parse("2026-12-14T23:58:30Z");
  }

  @Test
  public void day() {
    // Use case: A login that has sent its emails for the day is refused in every later minute of that UTC day, and
    // may send again when the next day starts.
    RateLimiter limiter = new RateLimiter(2, 3, () -> now);
    assertTrue(limiter.allow("acme", 2));

    // The next minute of the same day: one is left of the day's three.
    now = now.plusSeconds(60);
    assertFalse(limiter.allow("acme", 2));
    assertTrue(limiter.allow("acme", 1));
    assertFalse(limiter.allow("acme", 1));

    // The minute after that is the next day.
    now = now.plusSeconds(60);
    assertTrue(limiter.allow("acme", 2));
  }

  @Test(dataProvider = "badLimits")
  public void limits_notPositive(int perMinute, int perDay) {
    // Use case: A limit of zero or less is rejected, because the relay would then send nothing.
    IllegalArgumentException e = expectThrows(IllegalArgumentException.class, () -> new RateLimiter(perMinute, perDay, () -> now));
    assertEquals(e.getMessage(), "The limits per minute [" + perMinute + "] and per day [" + perDay + "] must both be greater than zero");
  }

  @DataProvider
  public Object[][] badLimits() {
    return new Object[][]{
        {0, 10},
        {-1, 10},
        {10, 0},
        {10, -1}
    };
  }

  @Test
  public void minute() {
    // Use case: A login may send up to its limit in a minute and no more, emails that are refused are not counted,
    // each login has its own count, and the count starts again with the next minute.
    RateLimiter limiter = new RateLimiter(3, 100, () -> now);
    assertTrue(limiter.allow("acme", 1));
    assertFalse(limiter.allow("acme", 3));
    assertTrue(limiter.allow("acme", 2));
    assertFalse(limiter.allow("acme", 1));
    assertTrue(limiter.allow("globex", 3));

    // The last second of the same minute, then the first of the next.
    now = Instant.parse("2026-12-14T23:58:59Z");
    assertFalse(limiter.allow("acme", 1));
    now = Instant.parse("2026-12-14T23:59:00Z");
    assertTrue(limiter.allow("acme", 3));
  }
}
