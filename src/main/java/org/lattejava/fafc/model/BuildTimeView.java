/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.model;

import module java.base;

/**
 * Data shown on the build time page: the time in the timesheet, by day and by task, next to the estimate of the
 * FusionAuth team.
 */
public record BuildTimeView(List<TimesheetEntry> entries) {
  /**
   * The name of Claude's part of a bar. It is always the last part.
   */
  public static final String CLAUDE = "Claude";

  /**
   * The estimate of the FusionAuth team, and what it comes to when a month is 13/3 weeks, a week is 5 days of 8 hours,
   * and one engineer does the work.
   */
  public static final int ESTIMATE_MONTHS = 3;
  public static final int ESTIMATE_WEEKS = 13;
  public static final int ESTIMATE_CALENDAR_DAYS = ESTIMATE_WEEKS * 7;
  public static final int ESTIMATE_HOURS = ESTIMATE_WEEKS * 5 * 8;

  private static final DateTimeFormatter DAY_FORMAT = DateTimeFormatter.ofPattern("EEE, MMM d", Locale.US);

  public BuildTimeView {
    entries = List.copyOf(entries);
  }

  private static String hours(double minutes) {
    return String.format(Locale.US, "%.1f", minutes / 60);
  }

  private static String percent(double part, double whole) {
    return whole > 0 ? String.format(Locale.US, "%.2f", part / whole * 100) : "0";
  }

  private static String times(double big, double small) {
    return small > 0 ? String.valueOf(Math.round(big / small)) : "0";
  }

  /**
   * @return How many days the work ran over, from the first day in the timesheet to the last.
   */
  public long calendarDays() {
    if (entries.isEmpty()) {
      return 0;
    }

    var dates = entries.stream().map(TimesheetEntry::date).sorted().toList();
    return ChronoUnit.DAYS.between(dates.getFirst(), dates.getLast()) + 1;
  }

  public String calendarPercent() {
    return percent(calendarDays(), ESTIMATE_CALENDAR_DAYS);
  }

  public String calendarTimes() {
    return times(ESTIMATE_CALENDAR_DAYS, calendarDays());
  }

  public String claudeHours() {
    return hours(claudeMinutes());
  }

  public double claudeMinutes() {
    return entries.stream().mapToDouble(TimesheetEntry::claudeMinutes).sum();
  }

  /**
   * @return A bar for each day, oldest first, sized against the longest day.
   */
  public List<Bar> days() {
    return bars(entry -> DAY_FORMAT.format(entry.date()));
  }

  public String hoursPercent() {
    return percent(totalMinutes() / 60, ESTIMATE_HOURS);
  }

  public String hoursTimes() {
    return times(ESTIMATE_HOURS, totalMinutes() / 60);
  }

  /**
   * @return The names of the people in the timesheet, in the order they first appear.
   */
  public List<String> people() {
    return entries.stream().map(TimesheetEntry::person).distinct().toList();
  }

  public String peopleHours() {
    return hours(peopleMinutes());
  }

  public double peopleMinutes() {
    return entries.stream().mapToDouble(TimesheetEntry::personMinutes).sum();
  }

  /**
   * @return A bar for each person and one for Claude, sized against the longest.
   */
  public List<Bar> totals() {
    List<String> names = new ArrayList<>(people());
    names.add(CLAUDE);

    List<Bar> bars = new ArrayList<>();
    for (int i = 0; i < names.size(); i++) {
      String name = names.get(i);
      double minutes = name.equals(CLAUDE) ? claudeMinutes() : entries.stream().filter(entry -> entry.person().equals(name)).mapToDouble(TimesheetEntry::personMinutes).sum();
      bars.add(new Bar(name, List.of(new Segment(name, i, minutes)), 0));
    }

    return sized(bars);
  }

  /**
   * @return A bar for each task, longest first, sized against the longest task. Rows with the same task name are added
   *     together.
   */
  public List<Bar> tasks() {
    return bars(TimesheetEntry::task).stream()
                                     .sorted(Comparator.comparingDouble(Bar::minutes).reversed())
                                     .toList();
  }

  public String totalHours() {
    return hours(totalMinutes());
  }

  public double totalMinutes() {
    return peopleMinutes() + claudeMinutes();
  }

  /**
   * Adds the rows up by label, keeping the order in which the labels first appear. Each bar has a part for each person
   * and a last part for Claude.
   */
  private List<Bar> bars(Function<TimesheetEntry, String> label) {
    List<String> people = people();
    Map<String, double[]> sums = new LinkedHashMap<>();
    for (TimesheetEntry entry : entries) {
      double[] sum = sums.computeIfAbsent(label.apply(entry), _ -> new double[people.size() + 1]);
      sum[people.indexOf(entry.person())] += entry.personMinutes();
      sum[people.size()] += entry.claudeMinutes();
    }

    List<Bar> bars = new ArrayList<>();
    sums.forEach((name, sum) -> {
      List<Segment> segments = new ArrayList<>();
      for (int i = 0; i < sum.length; i++) {
        segments.add(new Segment(i < people.size() ? people.get(i) : CLAUDE, i, sum[i]));
      }

      bars.add(new Bar(name, segments, 0));
    });

    return sized(bars);
  }

  private List<Bar> sized(List<Bar> bars) {
    double max = bars.stream().mapToDouble(Bar::minutes).max().orElse(0);
    return bars.stream().map(bar -> new Bar(bar.label(), bar.segments(), max)).toList();
  }

  /**
   * One bar of a chart.
   *
   * @param label    What the bar is for: a day, a task, or a name.
   * @param segments The parts of the bar: one for each person, then Claude.
   * @param max      The minutes of the longest bar of the chart.
   */
  public record Bar(String label, List<Segment> segments, double max) {
    public String hoursDisplay() {
      return hours(minutes());
    }

    public double minutes() {
      return segments.stream().mapToDouble(Segment::minutes).sum();
    }

    public String minutesDisplay() {
      return String.valueOf(Math.round(minutes()));
    }

    /**
     * @return The length of the bar as a share of the longest bar, for a CSS width or height.
     */
    public String percent() {
      return BuildTimeView.percent(minutes(), max);
    }

    /**
     * @return The length of a part as a share of this bar, for a CSS width or height.
     */
    public String percent(Segment segment) {
      return BuildTimeView.percent(segment.minutes(), minutes());
    }
  }

  /**
   * One part of a bar.
   *
   * @param name    Whose time it is.
   * @param index   Its place in the list of people, which picks its color. Claude comes after the last person.
   * @param minutes The time.
   */
  public record Segment(String name, int index, double minutes) {
    public boolean claude() {
      return name.equals(CLAUDE);
    }

    public String minutesDisplay() {
      return String.valueOf(Math.round(minutes));
    }
  }
}
