# Results and errors

Read when a window shows a result, a warning, an error or a code.

## The four states
Same names as the log levels in `logging-standards`, so the screen and the log match.

| State | Color | Icon | Use when | Always say |
|---|---|---|---|---|
| Success | Green | ✅ check in a circle | Everything asked for was done and checked | What was done |
| Warning | Amber | ⚠ exclamation in a triangle | It ran, but something needs a look: part failed, was stopped, or needs a restart | What to check, and what did work |
| Error | Red | 🛑 cross in an octagon | The main thing wasn't done | What failed, what to do next, the code, the log |
| Info | Blue | ℹ letter i in a circle | Neutral fact, such as a finished preview | The fact |

- Color the icon and heading only. Other text keeps the normal color. An error under a field is one short line, so it's red with the word "Error".
- Put the state word in the heading: "Warning: The folder was already there".
- Amber, not yellow: yellow text can't be read on white.
- The exact shades, light and dark, are in `$ThemeColors` in `template-wizard.ps1`. The status colors in `visual-standards` are chart fills and too light for text.
- WPF draws emoji in black and white, so the template draws these shapes itself. Use emoji only where they show in color, such as Markdown.
- On screen, these icons mean the result. In chat, `governance` gives ✅ ⚠ 🛑 other meanings. Don't mix the two.

## Where it shows
| What happened | Where |
|---|---|
| A bad entry | Under its field, with focus moved to the first one |
| A problem with the whole page, or an unexpected error | Bar at the top of the page |
| The work ended | Its own result page, with **Open log** and **Copy details** |
| A decision that can't wait | Pop-up, with buttons named after the actions |

## Error codes
1. **Show it when it happens,** on its own line: `Error code: 1603`. A warning says `Code: 3010`, because a needed restart isn't an error.
2. **Log the same code** in the same words, on the line for the item that failed and on the result line.
3. **Pass it on unchanged.** Use the code from whatever failed:
   - Installer or other program: its exit code, such as `1603`.
   - Deployment wrapper package: the wrapper's code, such as `70010`, with its meaning from `exit-codes.md` in `logging-standards`.
   - PowerShell or Windows: the innermost exception's `HResult` in hex, such as `0x80070005` (`Get-ErrorCode` in the template).
   - `0x80131500` and `0x80131501` are what .NET gives any plain error. They say nothing, so treat them as no code.
4. **🛑 Never invent a code or a meaning.** No code: leave the line out. Meaning unknown: show the code and the original message.
5. **Never a code alone.** Plain words first, then the code.
6. **Several failures:** show the first problem and every different code. The log has one line per item.
7. The script's own exit code goes on the log's end line, not on the screen.
8. A bad entry has no code and isn't logged as an error.

## Exit code of the script
Follow `logging-standards` rule 8. For a window started by a person:

| Ended as | Exit code |
|---|---|
| Success, Info, or cancelled before any work | 0 |
| Warning, and everything asked for was done | 0 |
| Warning, and something wasn't done | 1 |
| Error | 2 |

An install wizard does the same, and shows the installer's own code on screen and in the log. A deployment wrapper package returns the wrapper's code instead.

## Wording
- Say what happened, why if known, and what to do next. Don't blame the person or apologize.
- 🛑 "An error has occurred. Operation failed."
- ✅ "Error: The folder wasn't created. Access to the path is denied. Next: choose another location, then run this again. Error code: 0x80070005"
- Don't claim more than was checked: "The installer finished" isn't "Sample App is installed". Check that it's there first.
- An installer's message can hold names or paths. Remove member data before showing or logging it.
