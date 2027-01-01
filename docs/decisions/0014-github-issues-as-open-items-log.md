# 0014. Use GitHub Issues as the open items log for repos on GitHub

- **Date:** 2026-12-31
- **Status:** Accepted
- **Replaces:** none. Narrows 0012, which put every project's log in `docs/open-items.md`.

## Context
The `github-standards` skill recommends Issues for tracking work. Keeping `docs/open-items.md` as well would give one repo two lists that drift apart.

## Decision
A repo on GitHub uses its Issues as the open items log. Every other project keeps `docs/open-items.md`. No repo keeps both.

## Alternatives considered
- **`docs/open-items.md` everywhere:** works without GitHub, but every note needs a commit, and a pull request can't close an entry.
- **A Projects board:** more upkeep than one person's list needs.
- **Do nothing:** assistants would have two rules to choose from.

## Consequences
- A pull request can close the item it fixes.
- An assistant without GitHub access, such as work Copilot, can't read the list. Work projects there aren't on GitHub, so they keep the file.
- Issues on a public repo can be read by anyone, so the text is shown to the user before it is posted.
