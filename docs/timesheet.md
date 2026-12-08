# Timesheet

All times are in minutes.

## How time is counted

| Person | Rule                                                                                         | Source                          |
|--------|----------------------------------------------------------------------------------------------|---------------------------------|
| Brian  | Time spent typing messages to Claude. Estimated: characters typed, at 40 words per minute and 5 characters per word (200 characters per minute) | Session records (message text) |
| Claude | Time from when a message arrives to the end of Claude's work on it, including research agents | Session records (timestamps)    |

Typing time is not recorded anywhere, so Brian's time is an estimate. The character counts are kept below so it can be recalculated with a different typing speed.

## Totals

| Person | Minutes |
|--------|---------|
| Brian  | 97      |
| Claude | 76      |

## 2026-12-07

| Task                         | Brian: messages | Brian: characters | Brian: minutes | Claude: seconds | Claude: minutes |
|------------------------------|-----------------|-------------------|----------------|-----------------|-----------------|
| Clickable prototype          | 2               | 1,387             | 7              | 403             | 7               |
| Architecture design document | 10              | 2,308             | 32             | 971             | 16              |
| Timesheet request            | 1               | 233               | 1              | Not counted     | Not counted     |
| **Total**                    | 13              | 3,928             | 40             | 1,374           | 23              |

- The prototype prompt (1,375 characters) is counted as typed, even if it was written in an editor first.
- The architecture task includes the questions and answers about PgBouncer, role limits, and durable names.
- Claude's time on the timesheet itself is not counted. Claude's time covers the prototype and the design document only.

## 2026-12-08

| Task                        | Brian: messages | Brian: characters | Brian: minutes | Claude: seconds | Claude: minutes |
|-----------------------------|-----------------|-------------------|----------------|-----------------|-----------------|
| Application bootstrap       | 3               | 1,196             | 6              | 626             | 10              |
| Code review                 | None            | None              | 40             | None            | None            |
| Database and services       | 4               | 458               | 2              | 802             | 13              |
| AWS bootstrap Terraform     | 3               | 543               | 3              | 938             | 16              |
| FusionAuth memory reduction | 5               | 329               | 2              | 235             | 4               |
| Organization onboarding     | 4               | 499               | 2              | 612             | 10              |
| Timesheet requests          | 5               | 369               | 2              | Not counted     | Not counted     |
| **Total**                   | 24              | 3,394             | 57             | 3,213           | 53              |

- The bootstrap task covers FusionAuth login and registration, the account home page, the Dockerfile, the package change, and the commit.
- Code review is Brian's time reading code: 10 minutes on the bootstrap code, and 30 minutes Brian added later in the day. Both are figures Brian gave, not estimates from typing.
- The database task covers the PostgreSQL schema and migrations, jOOQ code generation, the organization and member domain objects, services, and tests, the commit, and landing the branch on `main`.
- The database task counts the `/complete-branch` command as 16 typed characters.
- The Terraform task covers the research on AWS project account limits, the Terraform files in `src/main/terraform`, and the steps to run them.
- The Terraform task leaves out 42 minutes when a question dialog was open and waiting for Brian.
- The memory task covers the EKS capacity estimate, the breakdown of FusionAuth container memory, and the tests of four JVM settings.
- The memory task leaves out 21 minutes when the test runs were going in the background.
- The onboarding task covers the organization check, the create organization form, the deployment progress page, the commit, and landing the branch on `main`.
- The onboarding task counts a 2-character message that was sent by accident.
- The last timesheet request also asked for the conversation exports. Claude's time on the exports is not counted.
- Claude's time on the timesheet itself is not counted.
