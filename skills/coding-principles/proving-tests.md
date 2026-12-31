# Proving that tests can fail

Read when you write, change or review tests. The rule is in `SKILL.md`; this is how to do it safely. The full practice, done by a tool, is called mutation testing.

## 1. 🛡 Make it safe first
- Break a scratch copy in a temp folder, never a production or shared copy. Never commit a break.
- 🛑 Before you remove a guard on something that deletes, sends or changes, check that the action itself is mocked or limited to the test's temp folder. With the guard gone, the action really runs.

## 2. 🎯 Pick the breaks
One per behavior that would hurt if it were wrong, one at a time:

| Behavior | Break |
|---|---|
| A check or guard (`-WhatIf`, `--write`, missing column) | Make it always pass |
| Handling a failure | Report success instead |
| A filter or condition | Flip it, or let everything through |
| The result itself | Return or write nothing, or use the wrong target |
| The exit code | Return 0 |

## 3. 🔍 Read the result
- ✅ **The matching test fails on its assertion:** proven.
- ⚠ **Every test fails, or none can load:** you broke the syntax or setup. Try a smaller break.
- 🛑 **Nothing fails:** the test is missing or too weak. Usual causes:
  - It checks that a file exists or a call happened, but not what is in it or where it went.
  - A mock hides the part you broke.
  - The test data gives the right answer either way.
  - The test loads another copy of the code.

Fix the test, not the break, then break the code again.

## 4. 🐞 Bug fixes
The bug is the break. Run the new test on the code without the fix: it must fail. Then run it with the fix.

## 5. 📝 Report it
| Broke | Caught by | After undo |
|---|---|---|
| Column check always passes | `test_missing_column` | 9 of 9 pass |
| IDs no longer read as text | 🛑 Nothing: every test ID column also held letters. Switched the test to an all-digit column, broke it again, caught | 9 of 9 pass |

Can't run code, as in work Copilot: give the user each break, the test command and the test that should fail. The tests stay ⚠ unproven until they send back the result. 🛑 Never report a break you didn't run.
