# Layouts

Read when building a window that isn't a wizard, or when unsure which layout fits.

## Pick one
| The person needs to | Use |
|---|---|
| Do a task once, in order, with choices | Wizard |
| Fill in a few fields and run it | Form: one page, up to about 7 fields |
| Change settings, in any order | Settings window |
| Watch status and act on items | Dashboard |

## Settings window
- Groups are tabs in one row, up to seven. With more groups, or names that don't fit one row, use a list down the left side. Never both.
- A setting that depends on another sits on the same tab. Switching tabs never saves, checks or changes anything.
- Buttons: **Save** and **Cancel**. Save checks every tab, opens the first one with a problem and names it.
- After saving, stay open and show a Success bar. Cancel drops the changes. The X with unsaved changes asks "Save your changes?" with Yes, No and Cancel; a standard message box is fine.
- The theme choice stays at the top right, applies at once and is saved with the other settings for each person.
- Log which settings changed, but never a password or key.

## Form
- One page, the same frame, no Back. The main button names the action.
- If the action changes or deletes something, add a review page. It's then a two-step wizard.

## Dashboard
- Most important status at the top left. Each status has an icon, a word and the time it was last checked.
- Use a table for items, with the actions for the selected item above it. An action that changes something asks first and names the items.
- Show the empty, loading and failed states: "No packages yet", "Loading", "Couldn't load, last updated 14:05".
- Charts follow `visual-standards`.

## Controls the template doesn't style
Drop-down lists, password boxes, list boxes and data grids stay light in dark mode until they have a style. Give each one a style that uses the theme brushes, as the text box has, before using it.

## Size
- A wizard starts at 760 by 600 and can be resized. Content scrolls; the title and buttons stay in place.
- The buttons must stay on screen on a 1366 by 768 screen at 150% scaling, which leaves about 911 by 512.

## Sources
- Microsoft's wizard and tab guides: https://learn.microsoft.com/windows/win32/uxguide/win-wizards and https://learn.microsoft.com/windows/win32/uxguide/ctrl-tabs. Written for Windows 7, so they're used for behavior, not looks.
- Windows type sizes: https://learn.microsoft.com/windows/apps/design/signature-experiences/typography
- Contrast: https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum
