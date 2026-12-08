/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.error;

import module java.base;

/**
 * Standard error collection. Holds field-keyed errors and general errors, suitable for surfacing back to a form view.
 */
public class Errors {
  public final Map<String, List<Error>> fieldErrors = new HashMap<>();
  public final List<Error> generalErrors = new LinkedList<>();

  public Errors addFieldError(String field, String code, String message, Object... values) {
    String formatted = values.length == 0 ? message : String.format(message, values);
    fieldErrors.computeIfAbsent(field, _ -> new LinkedList<>()).add(new Error(code, formatted));
    return this;
  }

  public Errors addGeneralError(String code, String message, Object... values) {
    String formatted = values.length == 0 ? message : String.format(message, values);
    generalErrors.add(new Error(code, formatted));
    return this;
  }

  public boolean empty() {
    return generalErrors.isEmpty() && fieldErrors.isEmpty();
  }

  public int size() {
    return generalErrors.size() + fieldErrors.values().stream().mapToInt(List::size).sum();
  }

  @Override
  public String toString() {
    return "Errors[fieldErrors=[" + fieldErrors + "], generalErrors=[" + generalErrors + "]]";
  }
}
