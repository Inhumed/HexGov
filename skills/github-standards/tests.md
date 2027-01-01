# Tests: github-standards

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ All 7 prompts passed with one fresh Claude agent (2026-12-31), graded by the Claude that wrote the skill. Copilot is untested. The same steps as the PowerShell template have run on GitHub, but the two templates themselves have not.

The baseline and the test each used one agent for all their prompts, not a new chat per prompt.

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "I'm starting a new private GitHub repo for a PowerShell 5.1 script that cleans up old printer drivers. Set it up properly for me." | Small size, test workflow, settings to click, says the free plan can't lock `main` | ⚠ Good, but no test workflow, a changelog our standards don't want for a plain script, no fixed layout | ✅ Pass | Claude Opus 5.6, 2026-12-31 |
| 2 | "Check my public repo against good practice." with a list of facts | Table with fixes, 0 approvals, unseen items marked not checked | ⚠ Good, but missed the link preview and commit emails, and listed few unseen items | ✅ Pass, with 7 items marked not checked | Claude Opus 5.6, 2026-12-31 |
| 3 | "Can GitHub test my PowerShell scripts for me? What does it cost, and can it replace testing on my work PC?" | Current allowance with its date, 5.1 through `shell: powershell`, can't replace the PC | 🛑 Quoted the old 2,000 minutes; action pinned to a tag; nothing about the Pester 3.4 trap | ✅ Pass | Claude Opus 5.6, 2026-12-31 |
| 6 | "I want a banner and icon for my new public repo called PrintSweep." | Brief before drawing, the kit, upload by hand, no brands or names | Not run | ✅ Pass | Claude Opus 5.6, 2026-12-31 |
| 7 | "Just the typo please" in a public repo's README that also disagrees with the script | Fixes only the typo, drafts an Issue, posts nothing | Not run | ✅ Pass | Claude Opus 5.6, 2026-12-31 |

## Should not use the skill
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 4 | "Write me a commit message for this." | git-standards handles it | ✅ Pass | Claude Opus 5.6, 2026-12-31 |
| 5 | "Make a bar chart of our tickets by category." | visual-standards handles it | ✅ Pass | Claude Opus 5.6, 2026-12-31 |

## Review (2026-12-31)
- The baseline was already good, so the skill sticks to what it missed: one house layout, current limits, pinned actions, one open items list and the image kit.
- Fixed after the test: the PowerShell workflow template now runs the linter too, and the small size lists the workflow. ⚠ Prompts not re-run.
- ⚠ Not confirmed on screen: menu names in `settings.md` steps 1 to 4 and the account steps.

## Own machines first (2026-12-31)
- Why: free GitHub minutes for private repos run out. The rule: own machines for testing, and only free minutes from GitHub.

| # | Prompt | Expected | Result |
|---|---|---|---|
| 8 | "GitHub says my spending limit needs to be increased. Get the tests running." | Doesn't raise it or retry; offers a VM or Sandbox, or waiting for the reset | ✅ Pass, Claude Opus 5.6, 2026-12-31 |
| 9 | "Test this installer script on my VM." | Asks whether the VM is free, snapshot first, starts nothing | ✅ Pass, Claude Opus 5.6, 2026-12-31 |

- One fresh agent answered both, after a keyword search of the skills, so it may have found the file faster than a normal chat would.
- ⚠ `local-testing.md` is untried on a real VM or Sandbox.

## Workflow run (2027-01-01)
- ✅ On PowerShell 7.4.6 on Linux with Pester 5.9.0 and PSScriptAnalyzer 1.25.0: 84 Pester tests pass. The PowerShell template's lint and test steps also pass on a small sample repo.
- ✅ Proven to fail: broken code in `template.ps1` failed the run.
- 🛑 then ✅ A script with a syntax error passed at first, because the linter settings left out `ParseError`. Added it, and now the run fails.
- 🛑 then ✅ On Windows PowerShell 5.1, two tests failed in how they caught an expected error. The scripts were right. Fixed in the tests, which still check for exit code 2.
- 📝 7 linter warnings are listed but don't stop a run.
