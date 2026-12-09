/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

/**
 * Reads the timesheet. The CSV is the record of the time spent, so the file is read on every call and the build time
 * page always shows what the file says.
 */
public class TimesheetService {
  /**
   * Characters a person types in a minute: 40 words of 5 characters. The timesheet rule sets this.
   */
  public static final double CHARACTERS_PER_MINUTE = 200;

  /**
   * Where the timesheet is, from the directory the app runs in. `latte bundle` copies it to the same place.
   */
  public static final Path TIMESHEET = Path.of("docs/timesheet.csv");

  private final Path file;

  public TimesheetService(Path file) {
    this.file = file;
  }

  /**
   * @return The view of the build time page, made from every row of the timesheet.
   */
  public BuildTimeView buildTime() {
    return new BuildTimeView(entries());
  }

  /**
   * @return The rows of the timesheet, in the order of the file.
   */
  public List<TimesheetEntry> entries() {
    List<String> lines;
    try {
      lines = Files.readAllLines(file);
    } catch (IOException e) {
      throw new UncheckedIOException("Unable to read the timesheet [" + file + "]", e);
    }

    // Only the last column, the note, may hold a comma, so the first eight are safe to split on one
    return lines.stream()
                .skip(1)
                .filter(line -> !line.isBlank())
                .map(line -> line.split(",", 9))
                .map(TimesheetService::toEntry)
                .toList();
  }

  private static double number(String cell) {
    return cell.isBlank() ? 0 : Double.parseDouble(cell.trim());
  }

  private static TimesheetEntry toEntry(String[] cells) {
    // Stated minutes replace the typing estimate
    double personMinutes = cells[5].isBlank() ? number(cells[4]) / CHARACTERS_PER_MINUTE : number(cells[5]);
    return new TimesheetEntry(LocalDate.parse(cells[0].trim()), cells[1], cells[2], personMinutes, number(cells[6]) / 60);
  }
}
