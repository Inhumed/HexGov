---
name: coding-principles
description: Sets language-neutral rules for code that people can read (names, structure, comments), for when to reuse code or keep it separate, for failures that must not stay hidden, and for proving that tests can fail. Use when writing, changing or reviewing code in any language, alongside that language's skill. Not for language-specific style, which the language skill covers.
---

# Coding Principles

`powershell-standards` and `python-standards` say *how* in each language.

## 👓 Readable by people
Write for a teammate who must fix this code without the author or an AI.
1. **🏷 Names say what things are.** Use full words, plus the unit or state where it matters: `$timeoutSeconds`, `$expiredLogs`, `is_active`. Only abbreviations the reader already uses (ID, URL, CSV).
2. **📖 The main flow reads like a summary.** The function names alone tell the steps. Give a step its own function when it has its own name; don't split out a trivial line.
3. **📏 Lines stay short.** 120 characters at most. Break a long expression into named steps.
4. **💬 Comments say why.** Give the reason, limit or workaround the code can't show. Add a plain-words line above anything hard to read at a glance, such as a regex. Update the comment with the code. 🛑 Never invent a reason: if you don't know it, say so in the handover.
5. **✂ Edits stay small.** In existing code, match its style and change only what was asked. List anything else worth fixing in the handover.

## ♻ Reuse
1. **🔍 Look first.** Check existing shared modules and functions before writing new code.
2. **🔁 Rule of three.** When you write the second copy of similar logic, note it in your handover, not in the code. On the third, extract it into a shared function or module.
3. **✅ Shared code earns its place.** It gets help text, tests and a clear name.
4. **✋ Don't force it.** Code that only *looks* similar but changes for different reasons stays separate. Ask: "If one changes, must the other?"
5. **🪶 Lighter options first.** Try a parameter, a config setting or a small helper in the same script first.
6. **📝 Record it.** Moving code into a shared module gets a short decision record (see `decision-records`).

## 🚨 Failures stay visible
1. **🛑 No hidden errors.** Never swallow an error or replace it with a value that looks real, such as 0 or an empty list. Handle it, record it and carry on, or stop.
2. **🔢 Count what was missed.** A run that carries on past failures ends with done, failed and skipped counts, names the failed items where that's safe, and doesn't report plain success.
3. **✅ Check the result.** "No error" isn't proof. Confirm the file, row or setting is there before reporting success. Treat an unexpected 0 rows as a failure.

## 🧪 Tests are proven
A test that never failed proves nothing.
1. **💥 Break it on purpose.** For each behavior that matters, break the code in a scratch copy, such as removing a check. The matching test must fail on its own assertion, not a syntax or setup error. If nothing fails, fix the test.
2. **↩ Undo and rerun.** All tests pass and no break stays in the diff.
3. **📝 Report it.** Name each break and the test that caught it. Not run: ⚠ unproven.

Read `proving-tests.md` first. One-off scripts can skip this, marked ⚠.

## Examples
🛑 `$x = $s -match '^INC\d{7}$'  # check s`
✅ `# INC, then exactly 7 digits` above `$isValidTicketId = $ticketId -match '^INC\d{7}$'`

🛑 "All 9 tests pass."
✅ "Removed the column check: `test_missing_column` failed. Undone: 9 pass."

## Guardrails
- 🛑 Never judge code as similar by its name or look. Compare what it does.
- 🛑 No framework before one small working version exists.
- 🛑 No shared code built for users who don't exist yet, or that hardcodes one project's paths or names.
