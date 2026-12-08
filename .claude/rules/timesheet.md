# Timesheet

Time is recorded in `docs/timesheet.csv`. `docs/timesheet.md` is a summary generated from it.

## Recording time

1. Append one row per person per task to the end of `docs/timesheet.csv`. Never reorder or rewrite existing rows; edit a row only to correct an error in it.
2. Regenerate `docs/timesheet.md` from the CSV before committing.
3. Commit both files together.

### Why

Appending to the end keeps merges between people clean. The CSV is the record, so if the summary is missed or goes stale it can always be rebuilt.

## Columns

| Column             | Meaning                                                                                              |
|--------------------|------------------------------------------------------------------------------------------------------|
| `date`             | Day the work was done, `YYYY-MM-DD`                                                                  |
| `person`           | First name of the person who drove the task                                                          |
| `task`             | Short task name                                                                                      |
| `messages`         | Number of messages the person typed to Claude                                                        |
| `characters`       | Characters in those messages                                                                         |
| `stated_minutes`   | Minutes the person gave directly, such as code review. When set, it replaces the typing estimate     |
| `claude_seconds`   | Seconds from each message arriving to the end of Claude's work on it, including research agents      |
| `excluded_seconds` | Seconds already left out of `claude_seconds` because Claude was waiting on the person or a background run |
| `note`             | What the task covered and anything unusual about the count                                           |

- Only `note` may contain commas, and it is always quoted. This keeps the first eight columns safe to split on `,`.
- Leave a cell empty when it does not apply. Claude's time on the timesheet itself is not counted.
- Take the counts from the session records, not from memory.

## Calculating

- A person's minutes for a row are `stated_minutes` if set, otherwise `characters / 200` (40 words per minute, 5 characters per word).
- Claude's minutes are `claude_seconds / 60`.
- Round only the figure being shown. Totals are calculated from the unrounded characters and seconds, so a total can differ by a minute from the sum of the rounded rows above it.

This prints the overall totals:

```bash
awk -F, 'NR>1 {m[$2] += ($6 != "" ? $6 : $5/200); c += $7} END {for (p in m) printf "%s %.0f\n", p, m[p]; printf "Claude %.0f\n", c/60}' docs/timesheet.csv
```

## Summary layout

`docs/timesheet.md` keeps its existing shape: the counting rules, a totals table with one row per person plus Claude, then one section per date with a row per CSV row, a total row per person, and the notes as a list.
