/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module org.lattejava.json;

/**
 * The parts of FusionAuth's answer about a user that the app reads.
 */
@JSON
public record FusionAuthUser(User user) {
  @JSON
  public record Registration(String applicationId, List<String> roles) {
  }

  @JSON
  public record User(String id, List<Registration> registrations) {
  }
}
