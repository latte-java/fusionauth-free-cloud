/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * The steps of creating an organization's FusionAuth instance, and the state of an instance that is being deleted.
 * The constants are in the order they happen, so they are not alphabetized.
 */
public enum DeploymentState {
  CREATING_DATABASE("Creating your isolated database"),
  CREATING_SERVER("Creating your isolated server"),
  STARTING_FUSIONAUTH("Starting up FusionAuth"),
  CONFIGURING_DNS("Setting up your DNS names"),
  DONE("Done!"),
  DELETING("Deleting your instance");

  /**
   * The steps of creating an instance, in order. The last one is the state of an instance that is ready.
   */
  public static final List<DeploymentState> CREATION_STEPS = List.of(CREATING_DATABASE, CREATING_SERVER, STARTING_FUSIONAUTH, CONFIGURING_DNS, DONE);
  public final String label;

  DeploymentState(String label) {
    this.label = label;
  }
}
