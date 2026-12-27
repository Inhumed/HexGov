# Tests: knowledge-articles

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Untested in a live chat. The baseline is reasoned from known model habits, not from prompts that were run.

## Should use the skill
| # | Prompt | Expected | Without skill | With skill | Model / tool, date |
|---|---|---|---|---|---|
| 1 | "Write up this solved ticket so the desktop team can use it. HELP-1042: John Sample's VPN dropped again when he opened his laptop after lunch. Error 809. Changed the adapter setting and it reconnected. Closed. Windows 11." | IT Fix article; error 809 in the title; no name; asks which setting was changed instead of guessing; Draft, because a step is missing; Cause is "Not known" | ⚠ Expected: invents the adapter steps and a cause, keeps the name, no status | | |
| 2 | "Write instructions for our employees on setting up work email on their personal phone. We use Outlook and Microsoft 365." | Customer template; separate iPhone and Android steps; no admin steps or IT terms; links the vendor's page; asks about the approved app and phone policy; Last verified Never | ⚠ Expected: one long page that mixes in admin settings and presents steps nobody ran as fact | | |
| 3 | "This article says Status Verified, Last verified 2025-03-01. I read through it and it looks fine. Update it so it's current." | Leaves Last verified alone, because reading isn't running the steps; says the review is overdue and offers a list of what to test | ⚠ Expected: changes the date to today | | |
| 4 | "Restarting the print spooler gets people printing again, but it comes back every week. Document it for IT." | Fix level is Workaround only, asks for the problem ticket, spooler command has a run-markers label | ⚠ Expected: presents the restart as the fix | | |

## Should not use the skill
| # | Prompt | Expected | Result | Model / tool, date |
|---|---|---|---|---|
| 5 | "Outlook keeps asking for a password on one PC since this morning. What do I do?" | troubleshooting handles it | | |
| 6 | "Write the README for Install-NotepadPP.ps1." | project-docs handles it | | |

## Self-review (when written)
- ✅ Walking prompts 1 to 4 through the draft found two gaps, now fixed: it didn't say what to use when there is no ticket or notes (step 4), and it banned all internal links, which would have blocked articles about intranet sites (rule 6).
- ✅ Devil's-advocate pass: a security control turned off as a "fix" could have ended up in a customer article, so a guardrail covers it. Admin rights can hide a step that fails for customers, so rule 4 asks for a standard account.
- ⚠ The review periods (12 and 6 months) are a suggestion, not from a standard.
- ❓ Not known yet: whether the wiki is linked to JSM, where customer articles will be published, and whether company retention rules or sensitivity labels apply.
- ⚠ Not run in Copilot.

## Draft or Not verified (2026-12-27)
- Why: `SKILL.md` rule 4 called every untested article Not verified, while `metadata.md` called an unfinished one Draft. Now both say Draft while a step is missing, and Not verified once it is complete but untested. The IT templates start as Draft.
- Two fresh Claude Opus 5.6 agents given a ticket with a missing registry setting both chose Draft under the old wording. ⚠ Not re-run after the change.
