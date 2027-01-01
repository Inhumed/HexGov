# HexGov

![HexGov banner: a copper hexagon machine with ants walking through glass tubes around a glowing keyhole](assets/hexgov-social-preview.png)

Portable governance and working skills, written in plain Markdown so they work in Claude, Copilot or any other LLM.

## Layout

Assistants start with `AGENTS.md`, which tells them to read `skills/skill-index/SKILL.md` first: it lists every skill and when to load it. `governance` and `phi-safety` are always on. `CLAUDE.md` and `.github/copilot-instructions.md` only point to `AGENTS.md`.

Every skill folder also has a `tests.md`: the prompts that prove the skill works, and their results. It is for people; the model doesn't need to load it.

- `skills/skill-index/SKILL.md` — one-line index of every skill.
- `skills/governance/SKILL.md` — the 5 core rules, when to ask or carry on, and the icon legend. Load at the start of every thread.
- `skills/governance/law-mapping.md` — how the original 16 laws map to the 5 rules. For your reference only; the model does not need it.
- `skills/phi-safety/` — spot, stop, replace and redact member data. Always on.
  - `SKILL.md` — HIPAA identifier checklist, stop rule, masking, keep it out of code.
  - `fake-sample-data.md` — obviously fake records for tests, examples and docs.
- `skills/requirements-clarification/SKILL.md` — ask sharp questions and confirm a brief before work starts. Load for vague asks or anything that changes data.
- `skills/implementation-planning/SKILL.md` — break bigger work into small steps, each with a proof, risks and rollback, and get approval before building. Load after the ask is clear.
- `skills/troubleshooting/` — find the proven cause of a failure. Load when something fails, gives odd numbers, or two reports disagree.
  - `SKILL.md` — reproduce, isolate, fix one thing, prove it.
  - `reconciling.md` — explain the gap between two reports, record by record.
- `skills/competing-hypotheses/SKILL.md` — Competing Hypotheses (ACH). Load to weigh causes, design or vendor choices, odd data, or any conclusion you'll rely on. `troubleshooting` calls it when a failure has two or more plausible causes.
- `skills/review-report/` — cited, answer-first reports from data or reviews, as Markdown and Excel. Load when summarizing a review, audit, scan or export for someone else.
  - `SKILL.md` — observation, conclusion and recommendation; 9 steps from question to check.
  - `citations.md` — citation rules and formats, including JSM exports and AI summaries.
  - `template-summary-report.md` / `template-findings-register.md` — default report and register layouts.
  - `workbook-layout.md` — the Excel copy: sheets, filters, native charts, file name.
- `skills/visual-standards/` — pick, build and check charts and diagrams. Load when a report, plan, review or doc needs a visual.
  - `SKILL.md` — 5 steps and 8 rules: one message per visual, real cited data, honest scales.
  - `chart-chooser.md` / `diagram-chooser.md` — which chart for which numbers; the 12 diagram types and when to use each.
  - `tools.md` — Excel (openpyxl), PNG (matplotlib) and Mermaid, with house-style snippets.
  - `palette.md` — series, status and neutral colors for light and dark mode.
- `skills/technical-debt/` — read-only sweep for technical debt, sorted, scored and ranked into a register. Load when looking for debt or cleanup candidates.
  - `SKILL.md` — 8 steps, scoring (interest, effort, risk, cause, owner) and 7 rules.
  - `categories.md` — the 7 categories with checks, including JSM exports.
  - `paydown.md` — how to pay debt down: steady allowance, quick wins, phased changes.
- `skills/devils-advocate-review/` — stress-test a finished answer, script, design or plan. Load before relying on or sharing work.
  - `SKILL.md` — six angles, ranked weak spots and a verdict.
  - `lenses.md` — 14 optional lenses for work the six angles don't fit.
- `skills/decision-records/` — numbered records of non-obvious choices.
  - `SKILL.md` — when, where, naming and rules.
  - `template.md` — copy into a project's `docs/decisions/`.
- `skills/coding-principles/` — language-neutral coding rules. Load with any coding skill.
  - `SKILL.md` — readable code, reuse (rule of three), failures that stay visible, and tests proven by breaking the code on purpose.
  - `proving-tests.md` — how to break code safely, read the result and report it.
- `skills/powershell-standards/` — PowerShell 5.1 rules. Load whenever a task involves PowerShell.
  - `SKILL.md` — naming, layout, safety, 5.1 compatibility, Pester testing, comments, Git, self-check.
  - `template.ps1` / `template.Tests.ps1` — starting skeletons for a script and its Pester 5 tests.
  - `PSScriptAnalyzerSettings.psd1` — linter settings that flag anything invalid in 5.1.
- `skills/python-standards/` — Python 3.12 rules. Load whenever a task involves Python.
  - `SKILL.md` — naming, safety, parameters, secrets, output, data files, dependencies, pytest, self-check.
  - `template.py` / `test_template.py` — starting skeletons for a data script and its pytest tests.
  - `pyproject.toml` — ruff linter settings (ruff 0.17.7 or later).
- `skills/logging-standards/` — where logs go, file names, line format, audit lines, retention and exit codes. Load for any script, installer or job that writes a log.
  - `SKILL.md` — the 8 rules, shared module and self-check.
  - `exit-codes.md` — deployment wrapper and pass-through exit codes for BMC packages.
  - `folders.md` — the `C:\Install` layout for BMC packages (Applications, Dependencies, Tools, Configurations, Fixes, Provisioning, plus Logs).
- `skills/gui-standards/` — one layout, theme and way of showing results for windows a script opens. Load when building a wizard, form, settings window or dashboard.
  - `SKILL.md` — 10 rules: frame, wizard order, tabs, review page, checks, progress, results, themes, accessibility.
  - `results.md` — Success, Warning, Error and Info: colors, icons, where each shows, and how error codes appear on screen and in the log.
  - `layouts.md` — which window to use, and the rules for settings windows, forms and dashboards.
  - `template-wizard.ps1` / `template-wizard.xaml` / `template-wizard.Tests.ps1` — a working PowerShell 5.1 WPF wizard to copy, with its Pester 5 tests.
  - `template-wizard.cs` — the same wizard in C# for .NET Framework 4.8, using the same `.xaml`. It builds with the compiler that comes with Windows.
- `skills/project-docs/` — READMEs, run steps, BMC deployment sections and change notes. Load when starting or handing over a project, packaging for BMC, or logging an open item.
  - `SKILL.md` — the 9 rules, example and self-check.
  - `open-items.md` — format and rules for a project's `docs/open-items.md`, the log of unanswered questions and known problems.
  - `template-readme.md` / `template-changelog.md` — copy into a project as `README.md` / `CHANGELOG.md`.
- `skills/knowledge-articles/` — support articles that explain how to fix an issue or do a task, for IT staff or for customers (employees). Load when a solved problem should be written up or an article is out of date.
  - `SKILL.md` — 6 steps and 9 rules, based on KCS (Knowledge-Centered Success).
  - `metadata.md` — the 9 fields, why each is there, status values, review dates and where they go in Confluence and Word.
  - `template-fix.md` / `template-how-to.md` — layouts for IT articles.
  - `template-customer.md` — one plain layout for customers, for a task or a simple fix.
- `skills/git-standards/` — Git rules for commits, branches, GitHub or share remotes, secrets and Windows files. Load whenever a task involves Git.
  - `SKILL.md` — rules 1-8 and LLM guardrails.
  - `remotes.md` — creating a share remote, GitHub and share practices. Read when setting up a remote or merging.
  - `publish-check.md` / `search-patterns.txt` — searches for secrets and private names before anything is shared more widely.
  - `gitignore.template` / `gitattributes.template` — copy into a repo as `.gitignore` / `.gitattributes`.
  - `pull_request_template.md` — GitHub PR template, doubles as the merge checklist for share repos.
- `skills/github-standards/` — one standard way to set up and check GitHub repos. Load when creating, tidying or reviewing a repo, or asking how best to use GitHub.
  - `SKILL.md` — set up and check modes, small and full repo sizes, 8 rules.
  - `settings.md` — the settings to click, for public and private repos.
  - `feature-guide.md` — what each GitHub feature is for, and when to skip it.
  - `testing.md` — what GitHub's machines can and can't prove, and what they cost.
  - `local-testing.md` — own VirtualBox VMs and Windows Sandbox first, then only free GitHub minutes.
  - `images.md` — the banner, icon and link preview kit.
  - `template-powershell-tests.yml` / `template-python-tests.yml` / `template-issue.md` — copy into a repo's `.github/`.
- `skills/run-markers/SKILL.md` — a colored label above every code window: normal, elevated or SYSTEM window, paste in an app, save as a file, or don't run. Load when a reply shows code to run, paste or save.
- `skills/deliver-code/` — hand back a code change as a hash-checked patch, whole file or apply script, only where the assistant can't write files or run Git (work Copilot).
  - `SKILL.md` — 8 rules, method table, hand-over order.
  - `methods.md` — hash check, patch, whole file and apply-script steps, rollback, failed checks.
  - `profile-template.md` — blank project profile (repository, backup, tests, file names); copy as `ProjectNameGoesHere.md`.
- `skills/session-handoff/SKILL.md` — one block to paste into a new chat, another assistant or a teammate's chat, so unfinished work carries on. Load when asked to hand off or resume.
- `skills/memory-curation/` — review saved assistant memories and draft a shorter replacement set. Load when memory is full, stale or being re-seeded.
  - `SKILL.md` — tests T0-T6, dispositions, output and stop rule.
- `skills/skill-authoring/` — how to write, revise or review a skill. Load when creating or fixing a skill.
  - `SKILL.md` — 8 steps from intent to pull request, description format, word budget.
  - `template.md` — blank skeleton for a new skill.
  - `tests.md` — test prompts and results; the layout every skill's `tests.md` copies.
  - `scripts.md` — when a skill should bundle a script, and the contract its PowerShell and Python versions share.
  - `template-script.ps1` / `template_script.py` (+ their tests) — matching starting skeletons for a skill's script.
  - `scripts/Test-Skill.ps1` / `scripts/check_skill.py` — skill checker: name, description, header that every tool can read, one SKILL.md per skill, word budget, tests.md, index and README lines, real-looking SSNs. Run before opening a PR.
- `skills/skill-stress-test/` — test whether fresh assistants follow the skills, or check a finished chat against its instructions. Uses 3 agents by default; say another number to shrink or grow it.
  - `SKILL.md` — agent table, the two modes, report format.
  - `core-messages.md` — 8 fixed messages with the expected behavior, so rounds can be compared.
  - `agent-prompts.md` — folder setup and the prompts for testers, grader and chat checker.
  - `manual-run.md` — running it by hand where agents aren't available, such as Copilot Chat.
- `tests/Invoke-RepoTest.ps1` — runs every Pester test and the linter on Windows PowerShell 5.1. GitHub runs it on each pull request (`.github/workflows/tests.yml`).
- `assets/` — HexGov artwork: the README and social preview banner, the icon (PNG and SVG), a simplified icon for small sizes, and a favicon.
- `docs/briefs/` — files to give an assistant so it can build something with you.
  - `bmc-packaging-builder.md` — interviews you, studies copies of BMC operational rules and drafts the `bmc-packaging` skill.

## Starter prompt

Pick the version that fits the chat tool.

### Chat tools that take separate files

Upload `AGENTS.md`, `skills/skill-index/SKILL.md`, `skills/governance/SKILL.md`, `skills/phi-safety/SKILL.md` and the skills the task needs. Then send this first:

```
Follow AGENTS.md for the HexGov skills I uploaded. Name the active skills in your first reply.
```

### Copilot 365

Copilot 365 won't take a `.zip`, so upload the whole library as one renamed file:

1. Get the ZIP: on GitHub, **Code > Download ZIP**.
2. Rename it from `<name>.zip` to `<name>.zip.log`. If Windows hides the `.zip` part, turn on **View > Show > File name extensions** in File Explorer first.
3. In a new chat, attach the file and send this as the first message:

```
The attached .zip.log file is my skills library. It is a ZIP file, not a log. I renamed it so it could be uploaded.

1. Change the name back to .zip and extract everything into a new folder, keeping the folder structure.
2. Find AGENTS.md in the extracted files. Read it and follow it for this whole chat. The paths in it start from the folder it is in.
3. Open other skill files from the extracted folder when a task needs them. If the extracted files are gone later in the chat, extract the attachment again.

If a step fails, stop and tell me which one. Don't guess what a file says.
In your first reply, tell me how many SKILL.md files you found and name the active skills.
```

⚠ The unzip steps are checked, but this prompt hasn't been tried in Copilot 365 yet.

## Use in Claude

This repo is also a Claude plugin (`.claude-plugin/`), so one import adds every skill in `skills/`.

1. In Claude, open **Customize > Plugins > Add > Add marketplace**.
2. Enter `Inhumed/HexGov`.
3. Select **HexGov**, then **Add**.
4. Optional: turn on **Sync automatically** for the marketplace, so merged changes arrive on their own.
5. A plugin doesn't load `AGENTS.md`, so add this line to your personal preferences in Claude's settings:

```
At the start of every chat, load the governance and phi-safety skills from the HexGov plugin and follow them throughout. Load other HexGov skills only when the task needs them, and name the active skills in your first reply.
```

⚠ This setup worked in the Claude app on 2026-12-23, but importing from this address hasn't been tested yet. The app imports every `SKILL.md` it finds under `skills/`, at any depth, so test samples use another file name.

## Check that a chat loaded them

The `🧭 HexGov active` line is only the assistant's word. When it matters, such as a new tool, a fresh upload or a long chat, paste this:

```
Check your setup. For steps 1 and 2, answer from what is already in this chat and don't open any files.

1. List every skill you've called active. For each one, copy one full sentence word for word from the last section of its SKILL.md. If you can't, write "not loaded". Don't fill in a sentence from memory or a guess.
2. List any skill that should be active but isn't.
3. Read the system clock now, with a command if you can run one. Give the date, time and time zone, and say where they came from. If you can't read a clock, write "no clock" and don't estimate.
```

- **Quotes:** search for each one in that skill's `SKILL.md`. No match means treat the skill as not loaded. A match shows the assistant has the text, not that it follows it; `skill-stress-test` checks that.
- **Time:** compare it with your own clock. Cloud chats often run on UTC, which is already tomorrow's date in a US evening, so tell the chat your time zone before it names files or writes logs.
- If something is missing, attach or import it again and start a new chat.

## Check the skills

Run the checker from the repo root before opening a pull request. It changes nothing.

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\skills\skill-authoring\scripts\Test-Skill.ps1
python skills/skill-authoring/scripts/check_skill.py
```

Add `-Skill <name>` / `--skill <name>` to check one skill. Exit codes: 0 no errors (warnings allowed), 1 errors found, 2 could not run. ⚠ The PowerShell version hasn't been run on Windows PowerShell 5.1 yet.

## Decisions

Non-obvious choices about this library are recorded in `docs/decisions/`, per `skills/decision-records/SKILL.md`.

## Adding a skill

Follow `skills/skill-authoring/SKILL.md`. A file meant only for people, like `tests.md`, starts with "For people, not the model." so the checker doesn't expect SKILL.md to point to it. In short: the folder name and `name` must match, keep it short and plain, test it, and add a line for it in `skills/skill-index/SKILL.md`.

## Repository

Public repo: https://github.com/Inhumed/HexGov. Changes follow `skills/git-standards/SKILL.md`: short-lived branches, `type: summary` commits, and pull requests into `main`.

## License

GPL-3.0 (see `LICENSE`). You're free to use, change and share these skills. If you share a changed version, it must stay under GPL-3.0 with its source open.
