/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.error;

/**
 * A single error: a code and a fully formatted, human-readable message.
 */
public record Error(String code, String message) {
  @Override
  public String toString() {
    return "Error[code=[" + code + "], message=[" + message + "]]";
  }
}
