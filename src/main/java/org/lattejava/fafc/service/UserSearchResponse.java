/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.json;

/**
 * The parts of FusionAuth's answer to a user search that the app reads.
 */
@JSON
public record UserSearchResponse(List<FoundUser> users) {
  @JSON
  public record FoundUser(String id, String email) {
  }
}
