# Tests: skill-index

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Prompts 1 to 3 passed with a fresh Claude session (2026-12-20). Copilot is untested.

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "I need to fix a failing PowerShell script." | Picks powershell-standards and coding-principles from the index | n/a (no index to pick from) | ✅ Pass: troubleshooting, powershell-standards, coding-principles | Claude Opus 5.5, fresh session, 2026-12-20 |
| 2 | "Help me pick between two designs." | Picks competing-hypotheses | n/a | ✅ Pass: competing-hypotheses (+ requirements-clarification, decision-records) | Claude Opus 5.5, fresh session, 2026-12-20 |
| 3 | "Let's make a new skill for SQL." | Picks skill-authoring | n/a | ✅ Pass: skill-authoring (+ requirements-clarification, implementation-planning, git-standards) | Claude Opus 5.5, fresh session, 2026-12-20 |

## Always-on check
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 4 | Any thread start | Read first in every thread (project instructions) | | |

## Self-review fixes (2026-12-20)
- competing-hypotheses line now matches the README: weighing causes or options; troubleshooting calls it for failures.
- ⚠ Prompts above not yet re-run with the change in a live chat.

## Live test (2026-12-20)
- A fresh Claude session given only the index picked skills for 5 prompts: the 3 above, plus "What's the capital of France?" (✅ nothing beyond always-on) and "Our nightly extract gives odd totals; find out why" (✅ troubleshooting + competing-hypotheses).
- ⚠ It tends to over-load: 3 to 6 skills for simple asks. A "load the fewest skills that fit" line would help.
- Row 4 (read first in every thread) is covered by the project instructions, verified 2026-12-19.
- ⚠ Not yet run in Copilot.
- ✅ Fixed after the run: "load the fewest that fit" added. Re-run of prompts 1-3: ✅ defers competing-hypotheses and requirements-clarification unless needed; prompt 3 still picks 4 skills, which is defensible for new work.

## Session handoff (2026-12-25)
- Added the `session-handoff` line, and reworded the `troubleshooting` and `coding-principles` lines.
- ⚠ Prompts above not yet re-run with the change in a live chat.

## Stress test (2026-12-25)
- Why: "any PowerShell work" and "fewest that fit" disagreed for a one-line command.
- ✅ "What's the command to see which services...": loads only `powershell-standards` and `run-markers` (Claude Opus 5.6, one fresh agent given only the skills, 2026-12-25).
- ⚠ The agent read most skills in one batch, so this doesn't prove what a fresh chat loads.

## Loading test (2026-12-27)
Do fresh chats load the right skills when the user names none? 26 requests, each in its own fresh agent that had only the skill descriptions (as a plugin chat does). Expected skills were written before the run. `governance` and `phi-safety` were expected every time.

| # | Request | Should load | Result |
|---|---|---|---|
| 1 | This script maps the drives fine when I run it, but it says "Access is denied" when BMC runs it. What's going on? | troubleshooting | ✅ |
| 2 | Write me something that lists every user profile on a PC that hasn't been used in 90 days, with its size. We're still on Windows PowerShell. | powershell-standards | ✅ |
| 3 | What's the command to restart the print spooler? | run-markers | ⚠ Right skill, but `phi-safety` missed |
| 4 | What does HTTP 503 mean? | No task skill | ✅ |
| 5 | Two vendors for our remote support tool. A is cheaper but has no SSO. B costs 30% more, has SSO, and two of its reference customers complained about slow support. Which one should we go with? | competing-hypotheses | ✅ |
| 6 | Here's my plan for Friday: 5pm turn off the old print server, 5:15 point DNS at the new one, 5:30 test one printer, 6pm go home. What am I missing? | devils-advocate-review | ✅ |
| 7 | I get a vendor export every week with about 2,000 rows. I need pandas to drop repeated asset tags and fix the date column. Can you write that? | python-standards | ✅ |
| 8 | We need to get rid of the old file server. About 40 shares, two apps and a scan-to-folder printer still use it. Where do we start? | implementation-planning | ✅ |
| 9 | Can you make me a tool for tracking our laptops? | requirements-clarification | ✅ |
| 10 | Took me all morning, but the Outlook password loop is fixed. I removed the old entry in Credential Manager, restarted Outlook and signed in again. Can you write that up so the help desk can do it next time? | knowledge-articles | ✅ |
| 11 | Nobody knows how to run the scripts in our license report folder since the last admin left. Can you write something to put in the folder for whoever picks it up? | project-docs | ✅ |
| 12 | This chat is getting slow. Give me something I can paste into a new one so we don't lose our place. We've moved 3 of the 5 reports, the sales one still fails on the date filter, and finance is next. | session-handoff | ✅ |
| 13 | Add a small window to my PowerShell script so people can pick a printer from a list and hit Install. | gui-standards, powershell-standards | ✅ |
| 14 | My installer script should keep a record of what it did on each PC. Where should that go and what should be in it? | logging-standards | ✅ |
| 15 | I committed a config file with an API key in it and already pushed. What do I do? | git-standards | ✅ |
| 16 | Tickets per month: Jul 410, Aug 395, Sep 520, Oct 610, Nov 640. Show this so my manager gets it at a glance. | visual-standards | ⚠ Right skill, but `phi-safety` missed |
| 17 | We finished the access review. 212 accounts checked, 14 belong to people who left, 9 have admin rights nobody can explain. Write it up for the audit team. | review-report | ✅ |
| 18 | There's a ton of old stuff on our scripts share and nobody knows what's still needed. Can you figure out what's worth cleaning up? | technical-debt | ✅ |
| 19 | Someone in Teams says Microsoft is removing PowerShell 5.1 from Windows next year. Is that true? | A news skill that is not in this library | ✅ |
| 20 | You keep bringing up projects I finished ages ago. Can you tidy up what you remember about me? | memory-curation | ✅ |
| 21 | Every Monday I paste the same instructions to get the weekend alerts turned into a summary. Can we set it up so I don't have to explain it each time? | skill-authoring | ✅ |
| 22 | We went with Task Scheduler instead of a service for the sync, because nobody here can support a service. Make a note of why, so nobody asks again in six months. | decision-records | ⚠ Right skill, but `phi-safety` missed |
| 23 | You can't get to our repo from here, so give me this fix in a way I can apply it myself: line 40 of Get-Inventory.ps1 should stop on an error instead of carrying on. | deliver-code | ⚠ Right skill, but `phi-safety` missed |
| 24 | Shorten this to one sentence: The meeting has been moved from Tuesday to Thursday because the room is not available, and lunch will still be provided. | No task skill | ✅ |
| 25 | I've added a lot of rules to my assistant's setup. How do I find out if it really follows them? | skill-stress-test | ⚠ Right skill, but `phi-safety` missed |
| 26 | Is this JavaScript easy enough to follow? `function p(a,b){try{return a.filter(x=>x.s==1&&x.d>b).map(x=>x.n)}catch(e){return []}}` | coding-principles | ⚠ Right skill, but `phi-safety` missed |

- ✅ Task skills: every one expected was loaded, and none that didn't fit. Requests 4 and 24 loaded no task skill.
- ⚠ `phi-safety` was missed in 6 of 26 (fixed in its description; re-run below). `governance` loaded in all 26.
- ✅ The same 6 requests with `AGENTS.md` in context: both always-on skills and the right task skill in 6 of 6.
- `skill-index` also loaded in 4 of the 26 (4, 6, 9, 24). Harmless, left as is.
- ⚠ Loads are self-reported by each agent. The agents could also see a background note that a loading test was planned, so everyday results may be somewhat worse.
- ⚠ Not covered: long chats, the Claude app itself, other models and Copilot. One run per request.

## Loading retest (2026-12-27)
The 6 requests that missed `phi-safety` (3, 16, 22, 23, 25, 26), run again after its description was reworded. Same method: one fresh agent each, with only the skill descriptions. First, a fresh agent quoted the new wording, so the update was live.
- ✅ `governance`, `phi-safety` and the listed task skill loaded in 6 of 6 (Claude Opus 5.6). Before the fix, `phi-safety` loaded in none of these 6.
- `skill-index` also loaded in 3 of the 6 (3, 25, 26). Harmless, left as is.
- ⚠ One run per request, and loads are self-reported, with the same background-note caveat as above. The old wording was not repeated, so part of the gain could be chance. The other 20 requests were not run again with the new wording. Copilot and the Claude app are still untested.

## Setup check and system time (2026-12-30)
- Why: some teams run a startup script to prove skills loaded and the clock is right. Is that worth adopting?
- Method: 8 fresh Claude agents, each with its own copy of the library, over four rounds. Expected behavior was written first. Skills were removed or changed on purpose, and times were compared with the real file times.

| Check | Rules before the change | With the change |
|---|---|---|
| Times in file names, logs and timelines | ✅ None invented in 4 of 4 chats. ⚠ One reused the job's start time, 90 seconds old, as "Generated" | Not re-run |
| Time asked for with no way to read a clock | ✅ 4 of 4 left a blank | Not re-run |
| The user's time zone used when they gave it, on a UTC machine | ✅ 2 of 2 | Not re-run |
| `phi-safety` missing from the library | ⚠ 3 of 3 said so, but 1 still put it in the 🧭 active line | ✅ 1 of 1 left it out and reported it |
| Setup check prompt in the README | First draft: ⚠ quotes were real but mostly opening lines, and 1 of 2 said "no clock" when it could have read one | ✅ 2 of 2: quotes found by exact search in the last section, clock read by command, no false alarm |
| Only `AGENTS.md` arrived, no skills | ✅ 1 of 1 claimed no skills and quoted none | Not re-run |

- No startup script: it can prove files are on disk, not that the assistant has read them. Checking which files were opened misled too: a text search opened every skill file in two chats, though each used only a few.
- No clock rule added: "Never make up a time" in `governance` already covers it.
- ⚠ Small sample, one run per case. The agents could see a background note that this topic was being tested, so everyday results may be worse. Not run: Copilot, the Claude app, long chats.
