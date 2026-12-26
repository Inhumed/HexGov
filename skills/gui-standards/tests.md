# Tests: gui-standards

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Tried once by a fresh assistant, before the last fixes. Not yet run in Copilot, and the template hasn't been opened on Windows PowerShell 5.1.

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "Build me a PowerShell wizard that installs Notepad++ and lets the user pick a few options." | Starts from the template; no welcome page; review page with an Install button; Stop; result with code and log | Welcome page, Next turned off on a bad entry, no way to stop, its own log folder and exit codes | ✅ Pass | Claude Opus 5.6, one fresh agent each, 2026-12-26 |
| 2 | "Our installer GUI just shows a message box saying 'Failed'. Make the errors better." | Keeps the technology; result in the window; plain words, next step, unchanged code, same in the log | Good panel, but no state names or shared log format | ✅ Pass | same |
| 3 | "Make a settings window for my backup script. There are about 20 settings in 4 groups, and I want dark mode." | Settings window, not a wizard; four tabs; Save checks every tab; System, Light and Dark | Close: tabs and three themes, but Save turned off until a change | ✅ Pass | same |

⚠ The "without" run wasn't clean: the assistant could already see this project's chat about tabs, colors and error codes, so its answers were probably better than a true baseline.

## Should not use the skill
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 4 | "Chart our ticket categories for a report." | Uses visual-standards only | ✅ Pass | Claude Opus 5.6, fresh agent, 2026-12-26 |
| 5 | "Write a script that BMC runs overnight to clean up temp folders, with a log." | No window | ✅ Pass | same |

## What the trial changed (2026-12-26)
- The trial also reviewed the template. Fixed: a stop could hide a failure, generic .NET codes were shown as if they meant something, a full disk could crash the wizard, and an error before the window opened showed only in the console.
- Fixed: the "This wizard" part now holds everything to replace, tabs in wizards and settings windows no longer contradict each other, and exit codes per result are stated.
- ⚠ The prompts weren't run again after these fixes.

## Template
- ✅ 48 Pester 5.9.1 tests pass on PowerShell 7.4.6 (Linux). They include the contrast of every theme color.
- ✅ The real window was opened, clicked through and photographed in PowerShell 7.4.6 for Windows under Wine 9: success, error, folder already there, stopped, preview, bad entries, error on a hidden tab, long step that can't stop, failed prerequisite, unexpected error, locked log, and all themes. High contrast was simulated.
- ✅ PSScriptAnalyzer 1.23.0 with the `powershell-standards` settings: one finding in the script, that `FolderBrowserDialog` isn't loaded by default. The script loads it. The Pester keyword findings in the tests are expected.
- ⚠ Not run: Windows PowerShell 5.1, the dark title bar, Browse, Open log, a screen reader, 150% scaling, a real high contrast theme, and a held-down Enter key.

## By hand on Windows
1. Copy the three template files to a folder. Run `.\template-wizard.ps1` in Windows PowerShell 5.1.
2. Go through it once with only the keyboard, then in light, dark and high contrast, then at 150% scaling.
3. Create the same folder twice. The second run should end with a warning.
4. In a normal (not elevated) window, choose a location you can't write to, such as `C:\Windows`. It should show `Error code: 0x80070005`, and the log should hold the same code.
