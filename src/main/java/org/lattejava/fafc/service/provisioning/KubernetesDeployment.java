/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module org.lattejava.json;

/**
 * The parts of a Kubernetes Deployment that show whether its pods run the latest version of it.
 */
@JSON
public record KubernetesDeployment(Metadata metadata, Status status) {
  private static boolean positive(Integer count) {
    return count != null && count > 0;
  }

  /**
   * @return True if every pod of the Deployment is of its newest version, and one is running and passing its readiness
   *     probe. While Kubernetes replaces a pod, the old pod is still available, so that alone is not enough.
   */
  public boolean ready() {
    if (metadata == null || status == null) {
      return false;
    }

    // The status describes an older version until the cluster has observed the newest one
    boolean current = metadata.generation() != null && status.observedGeneration() != null &&
        status.observedGeneration() >= metadata.generation();

    // A pod of an older version is counted in the replicas, but not in the updated replicas
    boolean replaced = positive(status.updatedReplicas()) && status.updatedReplicas().equals(status.replicas());
    return current && replaced && positive(status.availableReplicas());
  }

  @JSON
  public record Metadata(Long generation) {
  }

  @JSON
  public record Status(Integer availableReplicas, Long observedGeneration, Integer replicas, Integer updatedReplicas) {
  }
}
