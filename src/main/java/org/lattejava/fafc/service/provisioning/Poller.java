/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;

/**
 * Waits for something that becomes ready on its own time: a pod, a CloudFront tenant, a DNS change.
 */
public class Poller {
  /**
   * How many checks in a row may fail before the wait gives up. A check fails when the network or the service it asks
   * has a short problem, which is likely during a wait of many minutes.
   */
  public static final int MAX_FAILED_CHECKS = 5;
  private final Duration interval;
  private final Duration timeout;

  public Poller(Duration interval, Duration timeout) {
    this.interval = interval;
    this.timeout = timeout;
  }

  /**
   * Checks until the check passes. A check that throws is tried again after the interval. The wait gives up when
   * {@link #MAX_FAILED_CHECKS} checks in a row have thrown.
   *
   * @param what  What is being waited for, for the error message.
   * @param ready The check. It is always run at least once.
   * @throws ProvisioningException If the check has not passed when the timeout ends, or the thread is interrupted.
   * @throws RuntimeException      What the check threw, if it kept throwing.
   */
  public void await(String what, BooleanSupplier ready) {
    long deadline = System.nanoTime() + timeout.toNanos();
    int failedChecks = 0;
    RuntimeException lastFailure = null;
    while (true) {
      try {
        if (ready.getAsBoolean()) {
          return;
        }

        failedChecks = 0;
        lastFailure = null;
      } catch (RuntimeException e) {
        // An interrupted check must stop the wait, not be tried again
        if (Thread.currentThread().isInterrupted() || ++failedChecks >= MAX_FAILED_CHECKS) {
          throw e;
        }

        lastFailure = e;
      }

      if (System.nanoTime() >= deadline) {
        throw new ProvisioningException("Timed out after [" + timeout.toSeconds() + "] seconds waiting for " + what, lastFailure);
      }

      try {
        Thread.sleep(interval);
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
        throw new ProvisioningException("Interrupted while waiting for " + what, e);
      }
    }
  }
}
