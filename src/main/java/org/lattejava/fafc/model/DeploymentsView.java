/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * Data shown on the admin page that lists the active deployments.
 */
public record DeploymentsView(
    User viewer,
    List<Row> rows
) {
  private static final DateTimeFormatter CREATED_FORMAT = DateTimeFormatter.ofPattern("MMM d, yyyy HH:mm 'UTC'", Locale.US);

  public static DeploymentsView of(User viewer, List<DeploymentStatus> statuses) {
    List<Row> rows = new ArrayList<>();
    for (DeploymentStatus status : statuses) {
      Instance instance = new Instance(status.organization(), status.deployment());
      String created = CREATED_FORMAT.format(status.deployment().createdAt().atOffset(ZoneOffset.UTC));
      rows.add(new Row(status.organization().cloudId(), instance.cloudHost(), status.organization().name(), instance.namespace(), created, status.cluster(), status.emails()));
    }

    return new DeploymentsView(viewer, rows);
  }

  /**
   * @param state A cluster state.
   * @return How many of the deployments are in that state in the cluster.
   */
  public long count(ClusterState state) {
    return rows.stream().filter(row -> row.cluster() == state).count();
  }

  /**
   * @param cloudId   The cloud id of the organization.
   * @param host      The cloud name of the instance.
   * @param name      The name of the organization.
   * @param namespace The Kubernetes namespace that holds the instance.
   * @param created   When the deployment was created, for display.
   * @param cluster   What the cluster holds for the instance.
   * @param emails    The emails of the organization's members.
   */
  public record Row(String cloudId, String host, String name, String namespace, String created, ClusterState cluster, List<String> emails) {
    public String deletePath() {
      return "/account/admin/deployments/" + cloudId + "/delete";
    }

    public String url() {
      return "https://" + host;
    }
  }
}
