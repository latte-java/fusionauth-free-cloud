/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * One row of the timesheet in docs/timesheet.csv: the time one person and Claude spent on one task.
 */
public record TimesheetEntry(
    LocalDate date,       // day the work was done
    String person,        // first name of the person who drove the task
    String task,          // short task name
    double personMinutes, // stated minutes if given, otherwise the typing estimate
    double claudeMinutes  // Claude's working time
) {
  public TimesheetEntry {
    person = person != null ? person.trim() : null;
    task = task != null ? task.trim() : null;
  }
}
