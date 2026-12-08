/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

/**
 * The steps of creating an organization's FusionAuth instance. The constants are in the order the steps happen, so
 * they are not alphabetized.
 */
public enum DeploymentState {
  CREATING_DATABASE("Creating your isolated database"),
  CREATING_SERVER("Creating your isolated server"),
  STARTING_FUSIONAUTH("Starting up FusionAuth"),
  DONE("Done!");

  public final String label;

  DeploymentState(String label) {
    this.label = label;
  }
}
