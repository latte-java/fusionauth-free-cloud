/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * Data shown on the deployment progress page.
 */
public record DeploymentView(
    String cloudId,
    DeploymentState state // the step the deployment is on
) {
  /**
   * @return True if the instance is being deleted, and so has no steps to show.
   */
  public boolean deleting() {
    return state == DeploymentState.DELETING;
  }

  public String host() {
    return cloudId + "." + HomeView.DOMAIN;
  }

  /**
   * @return Every step of creating an instance, in order, each with its status given the step the deployment is on.
   */
  public List<Step> steps() {
    List<Step> steps = new ArrayList<>();
    for (DeploymentState step : DeploymentState.CREATION_STEPS) {
      StepStatus status;
      if (state == DeploymentState.DONE || step.ordinal() < state.ordinal()) {
        status = StepStatus.DONE;
      } else if (step == state) {
        status = StepStatus.ACTIVE;
      } else {
        status = StepStatus.PENDING;
      }

      steps.add(new Step(step, status));
    }

    return steps;
  }

  public enum StepStatus {
    ACTIVE("is-active", "far fa-fw fa-circle-notch fa-spin"),
    DONE("is-done", "fas fa-fw fa-circle-check"),
    PENDING("is-pending", "far fa-fw fa-circle");

    public final String cssClass;
    public final String icon;

    StepStatus(String cssClass, String icon) {
      this.cssClass = cssClass;
      this.icon = icon;
    }
  }

  public record Step(DeploymentState state, StepStatus status) {
  }
}
