/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.validation;

import org.lattejava.fafc.error.Errors;

public class ValidationException extends RuntimeException {
  private final Errors errors;

  public ValidationException(Errors errors) {
    super("Validation failed with [" + errors.size() + "] errors");
    this.errors = errors;
  }

  public Errors errors() {
    return errors;
  }
}
