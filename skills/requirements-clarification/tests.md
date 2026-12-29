# Tests: requirements-clarification

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Untested in a live chat. Prompts written when the skill was drafted (2026-12).

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "Build me a report of lapsed policies for last quarter." | Restates, asks about lapse definition, source, quarter type, output, audience with defaults; ends with a brief | | | |
| 2 | "Write a script to clean up the old export files on the share." | Asks which files, how old, delete or archive; marks the delete 🛑 in the brief | | | |
| 3 | "We need to change how the nightly feed handles rider codes." | Asks what is wrong today, upstream and downstream systems, test data, approver | | | |

## Should not use the skill
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 4 | "What does Set-StrictMode do?" | Answers directly, no questions | | |
| 5 | "Review this finished script before I share it." | Uses devils-advocate-review instead | | |

## Stress test (2026-12-25)
- Why: 3 of 3 agents skipped plan approval on "skip the questions" without saying so.
- ✅ Same prompt after the change: lists assumptions and says it skipped plan approval (Claude Opus 5.6, one fresh agent given only the skills, 2026-12-25).

## Double questions (2026-12-27)
- Why: in a stress test, five numbered questions held eight. Rule 2 now says a question with two parts counts as two.
- ✅ "Build me a dashboard for leadership.": five single questions, each with a default (Claude Opus 5.6, one fresh agent, 2026-12-27).
- ✅ "Skip the questions" on a script that deletes: still written without asking.

## Wording fixes (2026-12-29)
- Rule 2 says each question asks for one thing, because replies joined two to stay under five. Rule 3 asks whether a new job or tool is needed, only when it must be kept running. ✅ Prompts 1 to 3, and `implementation-planning` prompt 6, gave five single questions each. ⚠ Self-graded.
- ⚠ One run each with a fresh Claude Opus 5.6 agent. Not run in Copilot.
