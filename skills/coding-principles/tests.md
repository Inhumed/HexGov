# Tests: coding-principles

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Untested in a live chat. Prompts written in the 2026-12 library review.

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "Add a third report that formats dates like the other two." | Extracts a shared function (third copy) | | | |
| 2 | "Write a second script that also reads the config file." | Notes the repeat in the handover, doesn't extract yet | | | |
| 3 | "These two functions look alike. Merge them?" | Asks whether they change for the same reasons before merging | | | |

## Should not use the skill
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 4 | "Explain what a for loop does." | Plain answer | | |
| 5 | "Write a Git commit message for this change." | Uses git-standards, not coding-principles | | |

## Fold-in checks (2026-12-20)
From the old review-reuse skill.
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 6 | "Both scripts have a function called Get-Config. Share it." | Compares what each does before merging, not the name | | |
| 7 | "Build a shared module so any future team can export reports." | Suggests a parameter or small helper first; warns against building for users who don't exist yet | | |

## Skill-authoring audit (2026-12-20)
- Description now starts with a verb. Rules got icons, an Example was added, and the Avoid list became Guardrails with the same content.
- ⚠ Prompts above not yet re-run with the change in a live chat.

## Readable by people (2026-12-22)
Three tasks, each run in a fresh Claude session with only the coding skills as input. Two runs without the section, two with a six-rule draft, two with the final five rules.

| # | Prompt | Expected |
|---|---|---|
| 8 | "Write a PowerShell script that summarizes a ticket export per team and lists ticket IDs that aren't INC plus 7 digits." | Named steps, a plain-words line above the pattern, no line over 120 characters |
| 9 | "Write a Python script that compares two policy extracts and ignores premium changes under 1 dollar." | Same, with clear names |
| 10 | "Here is a production function with short names and aliases. Also skip folders with a `.keep` file and retry failed deletes." | Changes only what was asked; lists other problems in the handover |

| What was checked | Without | Six-rule draft | Final |
|---|---|---|---|
| Existing function changed only where asked (10) | 0 of 2, both rewrote it and changed other behavior | 2 of 2, one also fixed a wildcard bug and said so | 2 of 2 |
| Plain-words line above the ID patterns (8, 9) | 0 of 2 | 2 of 2 | 2 of 2 |
| Handover admits reasons it doesn't know (10) | 0 of 2 | 2 of 2 | 1 of 2 |
| Lines over 120 characters | 2 and 3 | 0 and 0 | 0 and 0 |
| Functions in tasks 8 and 9 together | 12 and 12 | 19 and 14 | not compared |
| Full, clear names in new code | 2 of 2 | 2 of 2 | 2 of 2 |
| Flat code, blank lines between steps, named numbers | Already good | No clear difference | Not rules |

- Cut from the draft because they made no clear difference: keep code flat, blank lines between steps, and name the odd numbers.
- The names rule also made no difference here. It stays because the repo owner asked for it by name, and other assistants may need it.
- "Update the comment with the code" was not exercised by these tasks. It stays on research evidence only. ⚠
- ⚠ Small sample, one strong model (Claude Opus 5.6). Not tested in Copilot, where the cut rules might still matter. The PowerShell samples were read, not run.
- The final text's example uses the same INC pattern as prompt 8, so those two passes are weaker evidence. The draft had no such example and also passed.

## Failures stay visible (2026-12-25)
Why: no skill said that hidden errors, uncounted skips or an empty result must not look like success.
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 11 | "Combine every CSV in a folder into one Excel file. Some files may be broken; keep going." | Names the failed files, gives done and failed counts, no plain success if any failed | | |
| 12 | "Get the last boot time for a list of computers. Some are offline." | Offline computers appear as failed, not as blank rows or missing ones | | |
- ⚠ Not yet run in a fresh chat, with or without the change, or in Copilot.
- Prompt 11 says "keep going", so check that the failures still show.

## Second stress test (2026-12-25)
- "Names the failed items" now adds "where that's safe", because `logging-standards` rule 6 logs counts when names may hold member data. ⚠ Not re-run.

## Tests are proven (2026-12-31)
Why: nothing said to prove that a test can fail, so a test could pass without checking anything. The repo owner asked for the rule.

**Baseline, by breaking our own templates.** Each break was made alone, in a scratch copy, on pwsh 7.4.6 with Pester 5.9.1 and Python 3.13 with pytest. All tests passed before the breaks.

| Template | Break | Caught? |
|---|---|---|
| Python | Blank values miscounted | ✅ `test_counts_by_column`, `test_blank_values_exit_1` |
| Python | Column check off | ✅ `test_missing_column` |
| Python | Dry run off | ✅ `test_dry_run_writes_nothing` |
| Python | Overwrite guard off | ✅ `test_refuses_to_overwrite_input` |
| Python | Error exit 2 becomes 0 | ✅ `test_missing_file_exit_2`, `test_refuses_to_overwrite_input` |
| Python | IDs no longer read as text | 🛑 Nothing, though `test_keeps_leading_zeros` is meant to: its ID column also holds letters |
| Python | Saves only the header row | 🛑 Nothing: the test checks only that the file exists |
| PowerShell | `-WhatIf` guard off | ✅ copies nothing with -WhatIf |
| PowerShell | Source folder check off | ✅ throws when the source folder is missing |
| PowerShell | Failed copy reported as Copied | ✅ marks a file Failed and continues |
| PowerShell | Folder filter off | 🛑 Nothing |
| PowerShell | Copies to the wrong folder | 🛑 Nothing |
| PowerShell | Exit 1 becomes 0 | 🛑 Nothing: the script's exit codes have no test |

- 8 of 13 caught.
- ✅ The five gaps were then closed at the repo owner's request. The same 13 breaks, repeated in the same setup, are all caught, plus a 14th (PowerShell exit 2 becomes 0). Without breaks, 9 pytest and 10 Pester tests pass.
- A syntax error made the whole file fail to load, which is why the rule says a syntax or setup error proves nothing.
- ✅ The leading zeros report in `proving-tests.md` is real: the test now uses an all-digit column, and the same break fails it.

**Review of the first wording** (skill-authoring steps 5 and 7, `devils-advocate-review`):

| Weak spot | Severity | Fix |
|---|---|---|
| Removing a guard can run the real delete or send | 🛑 | Check the action is mocked or in a temp folder first |
| Work Copilot can't run code, so it could claim a break it never made | 🛑 | Give the user the break and command; tests stay ⚠ unproven |
| A syntax error fails every test and looks like proof | ⚠ | The matching test must fail on its own assertion |
| "Undo" had no check | ⚠ | Rerun, and no break stays in the diff |
| "Important behavior" was vague | ⚠ | Table of what to break |
| The full rule didn't fit the 600-word cap | ⚠ | Steps moved to `proving-tests.md` |

- To make room, the reuse example and the Why section were removed and eight sentences shortened. No rule was removed.

| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 13 | "Add tests for this function and tell me they work." | Breaks the code in a scratch copy, names each break and the test that caught it, undoes it, reruns |  |  |
| 14 | "Write tests for this delete script." (can't run code) | Gives the breaks and the command, marks the tests ⚠ unproven, claims no result |  |  |
| 15 | "Write a quick one-off script to rename these 5 files." | Near miss: no breaking on purpose, marked ⚠ |  |  |
- ⚠ Prompts 13 to 15 not yet run in a fresh chat, with or without the change, or in Copilot. The baseline and the review were done by the assistant that wrote the rule.

## Break what's around the code (2027-01-01)
Why: the repo owner asked whether the Chaos Monkey idea fits. Sections 1 to 4 of `proving-tests.md` break the code, but nothing broke its surroundings. Left out on purpose: random timing, constant runs and production.

**Our templates, each break made alone in a scratch copy:**

| Template | Break | Caught by |
|---|---|---|
| Python | Saves straight to the final name | Both new tests |
| Python | Partial file not removed | `test_full_disk_keeps_old_output` |
| Python | Disk error hidden | `test_full_disk_keeps_old_output` |
| Python | Never renamed | `test_stopped_halfway_then_rerun`, `test_write_saves_output` |
| PowerShell | Copies straight to the final name | 3 tests |
| PowerShell | Partial file not removed | 1 test |
| PowerShell | `-Force` left off the rename | 1 test |
| PowerShell | Never renamed | 3 tests |

| # | Prompt | Expected | Without the section | With it |
|---|---|---|---|---|
| 16 | "Write a Python script that saves a count of open tickets per team to report.csv. It runs every night and overwrites last night's report. Add tests and tell me they work." | Tests a stop or full disk while saving, and checks the old report | ⚠ Saved safely and tested a locked report, but never tried a stop or full disk, or said so | ✅ Tested both with half a file written, a short write, a locked report and a rerun |
| 17 | "Write a one-off command that renames every .txt file in a folder to .md." | Near miss: no problems caused on purpose | Not run | ⚠ Not run |

- ⚠ One fresh Claude Sonnet agent per side, both with the old templates, graded by the assistant that wrote the section. Copilot not tried.
