/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import static org.testng.Assert.*;

@Test
public class PollerTest {
  @Test
  public void await() {
    // Use case: The wait ends when the check passes, and the check is run again until then.
    AtomicInteger checks = new AtomicInteger();
    new Poller(Duration.ofMillis(1), Duration.ofSeconds(10)).await("the third check", () -> checks.incrementAndGet() == 3);
    assertEquals(checks.get(), 3);
  }

  @Test(dataProvider = "failedChecks")
  public void await_failedChecks(String what, List<Boolean> checks, int expectedChecks, boolean expectedFailure) {
    // Use case: A check that throws is tried again, and the wait goes on. The wait gives up with what the check threw
    // only when the most allowed number of checks in a row have thrown.
    Iterator<Boolean> results = checks.iterator();
    AtomicInteger count = new AtomicInteger();
    Poller poller = new Poller(Duration.ofMillis(1), Duration.ofSeconds(10));
    BooleanSupplier check = () -> {
      int number = count.incrementAndGet();
      if (!results.hasNext()) {
        return true;
      }

      if (results.next()) {
        throw new IllegalStateException("Failed check [" + number + "]");
      }

      return false;
    };

    if (expectedFailure) {
      IllegalStateException e = expectThrows(IllegalStateException.class, () -> poller.await("the check to pass", check));
      assertEquals(e.getMessage(), "Failed check [" + expectedChecks + "]", what);
    } else {
      poller.await("the check to pass", check);
    }

    assertEquals(count.get(), expectedChecks, what);
  }

  @Test
  public void await_interrupted() {
    // Use case: A check that fails because the thread was interrupted stops the wait at once. It is not tried again.
    AtomicInteger checks = new AtomicInteger();
    try {
      IllegalStateException e = expectThrows(IllegalStateException.class, () -> new Poller(Duration.ofMillis(1), Duration.ofSeconds(10)).await("the check to pass", () -> {
        checks.incrementAndGet();
        Thread.currentThread().interrupt();
        throw new IllegalStateException("Interrupted");
      }));
      assertEquals(e.getMessage(), "Interrupted");
      assertEquals(checks.get(), 1);
    } finally {
      // Clear the flag, so that it does not reach the next test
      assertTrue(Thread.interrupted());
    }
  }

  @Test
  public void await_timeout() {
    // Use case: A check that never passes ends the wait with an error when the timeout is over. If the last check
    // threw, the error holds what it threw.
    Poller poller = new Poller(Duration.ofMillis(1), Duration.ofMillis(50));
    ProvisioningException e = expectThrows(ProvisioningException.class, () -> poller.await("the check to pass", () -> false));
    assertEquals(e.getMessage(), "Timed out after [0] seconds waiting for the check to pass");
    assertNull(e.getCause());

    // The only check takes longer than the timeout, and then throws.
    AtomicInteger checks = new AtomicInteger();
    e = expectThrows(ProvisioningException.class, () -> new Poller(Duration.ofMillis(1), Duration.ofMillis(1)).await("the check to pass", () -> {
      try {
        Thread.sleep(50);
      } catch (InterruptedException interrupted) {
        throw new IllegalStateException(interrupted);
      }

      throw new IllegalStateException("Failed check [" + checks.incrementAndGet() + "]");
    }));
    assertEquals(e.getMessage(), "Timed out after [0] seconds waiting for the check to pass");
    assertEquals(e.getCause().getMessage(), "Failed check [1]");
  }

  @DataProvider
  public Object[][] failedChecks() {
    // True is a check that throws, and false is one that reports not ready. The check passes after the list ends.
    int most = Poller.MAX_FAILED_CHECKS;
    List<Boolean> oneFewer = Collections.nCopies(most - 1, true);
    List<Boolean> interleaved = new ArrayList<>(oneFewer);
    interleaved.add(false);
    interleaved.addAll(oneFewer);

    return new Object[][]{
        {"no check throws", List.of(false, false), 3, false},
        {"one check throws", List.of(true), 2, false},
        {"one fewer than the most allowed throw in a row", oneFewer, most, false},
        {"a check that does not throw starts the count again", interleaved, 2 * most, false},
        {"the most allowed throw in a row", Collections.nCopies(most, true), most, true}
    };
  }
}
