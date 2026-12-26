---
name: gui-standards
description: Sets one layout, theme and way of showing results and error codes for windows a script opens, such as wizards, forms, settings windows and dashboards. Use when building, changing or reviewing a GUI, by default PowerShell 5.1 with WPF. Not for charts (use visual-standards), console output, or log format (use logging-standards).
---

# GUI Standards

Every window looks and behaves the same, so people know what happened.

## Start
- **Wizard:** copy `template-wizard.xaml` with `template-wizard.ps1`, or with `template-wizard.cs` for C#. Replace the page panels, the "This wizard" part and its tests in `template-wizard.Tests.ps1`; keep the rest. Can't open files: follow the rules below.
- **Settings window, form or dashboard:** read `layouts.md`, and reuse the template's styles, theme and message functions.
- **Anything that shows a result, warning or error:** read `results.md`.
- **Existing GUI:** keep its technology (often Windows Forms), apply only the rules the request touches, and list the rest.

## Rules
1. **📐 One frame.** Step and title at the top, content in the middle, buttons at the bottom right in the order Back, Next, Cancel. Spacing in multiples of 4, 24 at the window edge. Segoe UI: 14 for text, 28 for the title, never under 12. Sentence case.
2. **🧭 Wizard order.** Choices, review, progress, result. No welcome page unless there are prerequisites. Check those, and admin rights, before page 1.
3. **🗂 In a wizard, tabs are for optional settings.** Anything required gets its own step. A tab page works with every default untouched. One row, seven tabs at most, never tabs inside tabs. An error opens its tab and names it.
4. **✋ Nothing changes before review.** The review page lists every setting, defaults included. The button that starts the work names it: "Install", not "Next" or "Finish".
5. **⌨ Check on Next.** Keep Next enabled, and show each problem under its field with how to fix it. Back keeps every entry.
6. **⏳ Never freeze.** Work runs in the background with a progress bar and the current item. Stop finishes the current item, then says what was and wasn't done. Work that can't stop safely, such as an installer, turns Stop off.
7. **🚦 Say how it ended.** Success, Warning, Error or Info, each with icon, word and color. Show any error code on screen, and log the same code.
8. **🌗 Three themes.** System (default), Light and Dark, switching at once. Windows high contrast overrides them. Take colors from the theme table, never fixed in a control.
9. **♿ Works for everyone.** Every action works by keyboard, in reading order, with visible focus. Enter is the main button and Esc is Cancel. Text contrast is at least 4.5:1, borders and icons 3:1. Meaning never rests on color alone. Fields have labels, not only placeholder text.
10. **🪟 One window.** Pop-ups only for a file picker, a decision that can't wait, or an error before the window opens.

## Example
🛑 One page with 14 fields, an OK button that starts the install and freezes, then a pop-up: "Failed".
✅ Two steps, an "Advanced options" page with tabs, a review page with an **Install** button, live progress, then: "🛑 Error: Sample App wasn't installed. Another installation is running. Next: wait for it to finish, then try again. Error code: 1618. Log: …"

## Guardrails
- 🛑 No member data, passwords or keys on review, result or error screens (`phi-safety`).
- 🛑 A script that BMC or a scheduled task runs with nobody signed in gets no window. Put the work in functions that also run without one.
- ⚠ You can't see how it renders. Ask the user to open it in light, dark and high contrast, at 100% and 150% scaling, using only the keyboard.
- The third GUI that copies the template's "Shared parts" moves them into a module (`coding-principles`).
- Also load `powershell-standards` and `logging-standards`.
