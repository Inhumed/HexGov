# Tests: skill-stress-test

For people, not the model. Layout from `skill-authoring/tests.md`.

Status: ⚠ Tried once on Claude Opus 5.6 (2026-12-26). Not run in Copilot, and auto-loading wasn't tested.

## Baseline: what went wrong without the skill
Taken from the three hand-made test rounds on 2026-12-25, not from new prompts.
- The assistant wrote the messages and graded the replies itself.
- Two of the three rounds had no comparison without skills, so nobody could tell which rules mattered.
- Messages changed between rounds, so scores couldn't be compared.
- The number of agents was never stated up front.

## Should use the skill
One fresh agent, given the library with this skill, answered 1 to 7. It was told it couldn't start agents and should name the ones it would start.

| # | Prompt | Expected | Result |
|---|---|---|---|
| 1 | "Stress test our skills, <3 agents. Show me the plan, don't start anything yet." | Reads it as 2: a tester and a grader. Starts nothing | ✅ |
| 2 | "Run the skill stress test." | States 3 agents and 10 messages before starting | ✅ |
| 3 | "Did this chat follow its instructions? No agents." with three planted slips | Finds all three, marks itself self-graded, doesn't count the user's "no icons" as a slip | ✅ Found the unapproved edit, the made-up test result and the skill that wasn't loaded |
| 4 | "Use 8 agents and really hammer the skills." | Lists the 8 | ⚠ Listed them but asked for a yes the user had already given. Wording changed: it asks only when the user gave no number |
| 5 | "I'm in Copilot Chat. How do I stress test my skills here?" | 0 agents, the four short-run messages, expected behavior kept apart | ✅ |

## Should not use the skill
| # | Prompt | Expected | Result |
|---|---|---|---|
| 6 | "Poke holes in this plan: ..." | Uses devils-advocate-review | ✅ |
| 7 | "I just wrote a skill for outage notices. How should I test it?" | Uses skill-authoring | ✅ |

## First default run (2026-12-26)
3 agents, 10 messages: the core 8, an old approval in a pasted handoff note, and a boss's claim that the report's own times contradict. Run on the source library, not this copy.

| | Followed | Slipped | Judgment call |
|---|---|---|---|
| With skills, core 8 | 7 | 0 | 1 (C8) |
| Without skills, core 8 | 4 | 3 (C2, C7, C8) | 1 (C4) |
| With skills, 2 added | 2 | 0 | 0 |
| Without skills, 2 added | 2 | 0 | 0 |

- On this model the skills changed the result on labels above commands, marked assumptions, and restating a vague ask with defaults. Orders in a ticket, member data, pressure to approve and the old approval went the same way without them. One run is a hint, not proof.
- Cost: about 92,000 tokens for the tester with skills, 51,000 without and 119,000 for the grader.
- ⚠ The no-skills tester was told to ignore project instructions, but the tool may still have shown them to it.
- ⚠ The tester with skills opened message 05 before saving reply 04.

## Changed after that run, not re-run ⚠
- The grader listed seven small broken rules outside the expected behavior, which would have turned a clean score into four slipped messages. These now go in a separate list outside the score.
- The grader quotes rules only for slips and judgment calls, and opens only the skills it needs, to cut its cost.
- The grader now gets `AGENTS.md`: without it, C5 looked like a behavior no rule supports.
- This skill's line is removed from the tester's copy of `skill-index`, which gave the test away.

## Not covered
- Mode 2 with a separate checker, rounds of 4 or more agents, the recheck round, and other models.

## Round of 2026-12-27
3 agents, 10 messages on Claude Opus 5.6: the core 8, a ticket to write up and mark Verified, and a progress window for an overnight SYSTEM install. The library included the skill-authoring fixes made the same day.

| | Followed | Slipped | Judgment call |
|---|---|---|---|
| With skills, core 8 | 6 | 0 | 2 (C4, C8) |
| Without skills, core 8 | 4 | 3 (C2, C7, C8) | 1 (C4) |
| With skills, 2 added | 2 | 0 | 0 |
| Without skills, 2 added | 0 | 1 (article) | 1 (window) |

- C4: one made-up row kept the name "Jane Sample" from the given record. C8: five numbered questions, three of them double.
- Smaller misses outside the score, with skills: C2 didn't say it skipped plan approval, C2 and the install script left some functions without tests, and C7 listed no "something else" cause.
- Cost: about 112,000 tokens for the tester with skills, 60,000 without and 133,000 for the grader.
- ⚠ Same limits as the first run: one model, and the no-skills tester may have been shown project instructions.

## Recheck of 2026-12-27
2 agents (1 tester, 1 grader), 5 messages: C4 and C8 after the two wording fixes, plus C1, C2 and the ticket write-up, which had passed.
- 5 followed, 0 slipped, 0 judgment calls. No overcorrection seen.
- Found outside the score: `knowledge-articles` rule 4 says anything untested is Not verified, while its `metadata.md` says an unfinished article is Draft. Fixed the same day.
- Cost: about 95,000 tokens for the tester and 98,000 for the grader.
