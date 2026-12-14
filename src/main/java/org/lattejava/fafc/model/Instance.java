/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * An organization's FusionAuth instance, and the names of everything that belongs to it. Only the cloud name uses the
 * cloud id. Every other name uses the durable id, so a cloud id can change without anything else changing.
 *
 * <p>Both ids are checked here because the names are written into SQL statements, Kubernetes manifests, and DNS
 * records.
 */
public record Instance(
    String cloudId,
    String durableId
) {
  public static final String DOMAIN = "fusionauth-free.cloud";
  private static final Pattern CLOUD_ID = Pattern.compile("[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?");
  private static final Pattern DURABLE_ID = Pattern.compile("[a-z0-9]{32}");
  private static final String DURABLE_ID_CHARACTERS = "abcdefghijklmnopqrstuvwxyz0123456789";
  private static final SecureRandom RANDOM = new SecureRandom();

  public Instance {
    if (cloudId == null || !CLOUD_ID.matcher(cloudId).matches()) {
      throw new IllegalArgumentException("The cloud id [" + cloudId + "] is not a DNS label");
    }

    if (durableId == null || !DURABLE_ID.matcher(durableId).matches()) {
      throw new IllegalArgumentException("The durable id [" + durableId + "] is not 32 lowercase letters and digits");
    }
  }

  public Instance(Organization organization, Deployment deployment) {
    this(organization.cloudId(), deployment.durableId());
  }

  /**
   * @return A new durable id. The chance of two being the same is small enough to ignore, and the database rejects a
   *     repeat.
   */
  public static String newDurableId() {
    StringBuilder id = new StringBuilder(32);
    for (int i = 0; i < 32; i++) {
      id.append(DURABLE_ID_CHARACTERS.charAt(RANDOM.nextInt(DURABLE_ID_CHARACTERS.length())));
    }

    return id.toString();
  }

  /**
   * @return The name the customer uses by default. It points at the durable name.
   */
  public String cloudHost() {
    return cloudId + "." + DOMAIN;
  }

  /**
   * @return The name of both the PostgreSQL database and the role that owns it.
   */
  public String databaseName() {
    return "fa_" + durableId;
  }

  /**
   * @return The name that never changes, which the cloud name and any custom domain point at.
   */
  public String durableHost() {
    return durableId + ".durable." + DOMAIN;
  }

  /**
   * @return The only address that the email relay lets the instance send from. The view {@code smtp_logins} builds
   *     the same address.
   */
  public String emailAddress() {
    return cloudId + "@mail." + DOMAIN;
  }

  /**
   * @return The Kubernetes namespace that holds the instance.
   */
  public String namespace() {
    return "fa-" + durableId;
  }

  /**
   * @return The name CloudFront uses to reach the instance through the load balancer and the gateway.
   */
  public String originHost() {
    return durableId + ".origin." + DOMAIN;
  }
}
