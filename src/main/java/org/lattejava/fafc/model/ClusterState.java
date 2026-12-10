/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

/**
 * What the EKS cluster holds for an instance, as read from the cluster itself.
 */
public enum ClusterState {
  MISSING("Missing"),
  NOT_READY("Not ready"),
  RUNNING("Running"),
  UNKNOWN("Not checked");

  public final String label;

  ClusterState(String label) {
    this.label = label;
  }
}
