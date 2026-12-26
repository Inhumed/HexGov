# 0013. Windows opened by scripts use WPF

- **Date:** 2026-12-26
- **Status:** Accepted
- **Replaces:** none

## Context
Scripts need wizards and settings windows that look alike, support light and dark mode, and run on Windows PowerShell 5.1 with nothing to install. No existing window or screenshot was available to match.

## Decision
New windows use WPF, starting from `skills/gui-standards/template-wizard.ps1` and its `.xaml` file. The template carries its own light and dark colors, control styles and drawn icons. An existing GUI keeps its technology and only takes on the rules.

## Alternatives considered
- **Windows Forms:** also built in, but dark mode and display scaling take much more work.
- **A web page in a browser:** easiest to style, but needs a local server or a safe way to pass actions back to PowerShell.
- **A theme library or the .NET 9 WPF theme:** less code to own, but needs an install or a newer .NET than PowerShell 5.1 uses.

## Consequences
- The template is long, because standard WPF controls stay light in dark mode and each needs its own style.
- A control the template doesn't style yet, such as a drop-down list, needs a style before it's used in dark mode.
- The shared parts are copied with the template until a third GUI needs them. Then they move into a module.
