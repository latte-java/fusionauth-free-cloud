/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import java.nio.file.Files;

import static org.testng.Assert.*;

@Test
public class TimesheetServiceTest {
  private Path file;

  @AfterMethod
  public void deleteFile() throws IOException {
    Files.deleteIfExists(file);
  }

  @BeforeMethod
  public void writeFile() throws IOException {
    file = Files.createTempFile("timesheet", ".csv");
    Files.writeString(file, """
        date,person,task,messages,characters,stated_minutes,claude_seconds,excluded_seconds,note
        2026-01-05,Ann,Design,2,1200,,1800,,"A note, with commas, in it."
        2026-01-05,Ann,Code review,,,30,,,"Stated minutes."
        2026-01-05,Bob,Design,1,600,,600,120,"Same task as another person."
        2026-01-07,Bob,Design,4,2000,45,3600,,"Stated minutes replace the typing estimate."

        2026-01-07,Ann,Timesheet,1,200,,,,"No time for Claude."
        """);
  }

  @Test
  public void buildTime() {
    // Use case: The view adds the rows up into totals, and compares the hours and the calendar days with the estimate.
    BuildTimeView view = new TimesheetService(file).buildTime();
    assertEquals(view.people(), List.of("Ann", "Bob"));
    assertEquals(view.peopleMinutes(), 85.0);
    assertEquals(view.claudeMinutes(), 100.0);
    assertEquals(view.peopleHours(), "1.4");
    assertEquals(view.claudeHours(), "1.7");
    assertEquals(view.totalHours(), "3.1");
    assertEquals(view.calendarDays(), 3);
    assertEquals(view.hoursPercent(), "0.59");
    assertEquals(view.hoursTimes(), "169");
    assertEquals(view.calendarPercent(), "3.30");
    assertEquals(view.calendarTimes(), "30");
  }

  @Test
  public void buildTime_bars() {
    // Use case: The view makes a bar for each day in date order, a bar for each task with the longest first, and a bar
    // for each person and Claude. Each bar is sized against the longest of its chart.
    BuildTimeView view = new TimesheetService(file).buildTime();

    // The days, each with a part for each person and a last part for Claude
    List<BuildTimeView.Bar> days = view.days();
    assertEquals(days.stream().map(BuildTimeView.Bar::label).toList(), List.of("Mon, Jan 5", "Wed, Jan 7"));
    assertEquals(days.getFirst().segments(), List.of(
        new BuildTimeView.Segment("Ann", 0, 36), new BuildTimeView.Segment("Bob", 1, 3), new BuildTimeView.Segment("Claude", 2, 40)));
    assertEquals(days.getFirst().percent(), "74.53");
    assertEquals(days.getFirst().percent(days.getFirst().segments().getLast()), "50.63");
    assertEquals(days.getLast().percent(), "100.00");
    assertEquals(days.getLast().hoursDisplay(), "1.8");
    assertTrue(days.getFirst().segments().getLast().claude());
    assertFalse(days.getFirst().segments().getFirst().claude());

    // The tasks, with rows of the same name added together
    List<BuildTimeView.Bar> tasks = view.tasks();
    assertEquals(tasks.stream().map(BuildTimeView.Bar::label).toList(), List.of("Design", "Code review", "Timesheet"));
    assertEquals(tasks.stream().map(BuildTimeView.Bar::minutesDisplay).toList(), List.of("154", "30", "1"));
    assertEquals(tasks.get(1).percent(), "19.48");

    // The totals
    List<BuildTimeView.Bar> totals = view.totals();
    assertEquals(totals.stream().map(BuildTimeView.Bar::label).toList(), List.of("Ann", "Bob", "Claude"));
    assertEquals(totals.stream().map(BuildTimeView.Bar::minutesDisplay).toList(), List.of("37", "48", "100"));
    assertEquals(totals.getFirst().percent(), "37.00");
  }

  @Test
  public void buildTime_empty() throws IOException {
    // Use case: A timesheet with no rows gives a view of zeros and no bars instead of failing.
    Files.writeString(file, "date,person,task,messages,characters,stated_minutes,claude_seconds,excluded_seconds,note\n");
    BuildTimeView view = new TimesheetService(file).buildTime();
    assertEquals(view.totalHours(), "0.0");
    assertEquals(view.calendarDays(), 0);
    assertEquals(view.hoursTimes(), "0");
    assertEquals(view.calendarTimes(), "0");
    assertEquals(view.hoursPercent(), "0.00");
    assertEquals(view.days(), List.of());
    assertEquals(view.tasks(), List.of());
  }

  @Test
  public void entries() {
    // Use case: Each row becomes an entry. Stated minutes replace the typing estimate, an empty cell counts as no
    // time, a comma in the note does not shift the columns, and a blank line is skipped.
    assertEquals(new TimesheetService(file).entries(), List.of(
        new TimesheetEntry(LocalDate.of(2026, 1, 5), "Ann", "Design", 6, 30),
        new TimesheetEntry(LocalDate.of(2026, 1, 5), "Ann", "Code review", 30, 0),
        new TimesheetEntry(LocalDate.of(2026, 1, 5), "Bob", "Design", 3, 10),
        new TimesheetEntry(LocalDate.of(2026, 1, 7), "Bob", "Design", 45, 60),
        new TimesheetEntry(LocalDate.of(2026, 1, 7), "Ann", "Timesheet", 1, 0)
    ));
  }

  @Test
  public void entries_missingFile() throws IOException {
    // Use case: A timesheet that is not there fails with an error that names the file.
    Files.delete(file);
    UncheckedIOException e = expectThrows(UncheckedIOException.class, () -> new TimesheetService(file).entries());
    assertEquals(e.getMessage(), "Unable to read the timesheet [" + file + "]");
  }
}
