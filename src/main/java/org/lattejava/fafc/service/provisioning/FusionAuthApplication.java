/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module org.lattejava.json;

/**
 * The parts of FusionAuth's answer about an application that the app reads.
 */
@JSON
public record FusionAuthApplication(Application application) {
  @JSON
  public record Application(String id, OAuthConfiguration oauthConfiguration) {
  }

  @JSON
  public record OAuthConfiguration(String clientSecret) {
  }
}
