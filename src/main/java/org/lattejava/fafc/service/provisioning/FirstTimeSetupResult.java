/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module org.lattejava.fafc;

/**
 * What {@link DatabaseProvisioner#showFirstTimeSetup(Instance)} found in the database of an instance.
 */
public enum FirstTimeSetupResult {
  /**
   * Kickstart had marked First Time Setup as complete, and this call marked it as not complete.
   */
  CHANGED,
  /**
   * Kickstart has not finished, so there is nothing to change yet.
   */
  NOT_READY,
  /**
   * Kickstart has finished, and First Time Setup is not marked as complete.
   */
  UNCHANGED
}
