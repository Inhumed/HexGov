---
name: github-standards
description: Sets up and checks GitHub repos in one standard way (files, settings, issues, automatic tests, releases, images) and says which GitHub feature fits. Use when creating, tidying or reviewing a GitHub repo, making its banner or icon, or asking how best to use GitHub. Not for commits, branches or secrets (use git-standards) or README content (use project-docs).
---

# GitHub Standards

Keep every repo safe, easy to recognize and light enough for one person to run. Load `git-standards` for commits and `project-docs` for the README.

## Two modes
- **Set up:** pick the size, create the files, then give the settings as click-by-click steps from `settings.md`.
- **Check:** look only, change nothing. Report a table of item, what you found, and the fix, most important first. Mark what you couldn't see as ❓ not checked, never as fine.

## Pick the size
| | Small: a script or two | Full: public, long-lived or shared |
|---|---|---|
| Files | `README.md`, `.gitignore`, `.gitattributes`, code, `tests/` and their workflow | Small, plus `.github/pull_request_template.md`, `template-issue.md`, `docs/` and `AGENTS.md` if assistants work in it |
| Public only | `LICENSE`, chosen by the owner | The same, plus `SECURITY.md` if others install it |
| Images | None | The kit in `images.md` |

Not sure: start small. Add a folder only when something goes in it.

## Rules
1. **🏷 Say what it is.** A one-line description on every repo, plus 3 to 6 topics on public ones. Names are lowercase words with hyphens, unless the project already has a name.
2. **🌿 Protect `main`.** Public: a ruleset that requires a pull request with 0 approvals, and blocks force pushes and deletion. With 1 approval a person working alone can never merge. Private on the free plan: GitHub can't enforce it, so say so and keep to pull requests by habit.
3. **📌 One list of open work.** A repo on GitHub uses Issues, and any other project uses `docs/open-items.md` (see `project-docs`). Never keep both. Use a Projects board only when work spans several repos.
4. **🧪 Test before merging, and never pay for it.** Use the owner's own VM or Windows Sandbox when it is free (`local-testing.md`), otherwise only GitHub's free allowance. To use GitHub, read `testing.md`, then copy `template-powershell-tests.yml` or `template-python-tests.yml` to `.github/workflows/tests.yml`. Pin actions to a full commit SHA, because a tag can be moved to other code.
5. **🚀 Release on purpose.** Publish a release only when someone installs or downloads a version. Otherwise `main` is the current version.
6. **👀 Public means everything.** Issues, pull requests, commit names and emails, and images are visible too. Run `publish-check.md` from `git-standards` before a repo goes public.
7. **🎨 Images follow one kit.** Read `images.md` before making a banner, icon or link preview.
8. **✂ Leave out team features** such as `CODEOWNERS`, required reviewers and a code of conduct until a second person joins.

Asked which feature to use, or what one is for: read `feature-guide.md`.

## Example
Ask: "Set up a repo for my printer cleanup script."
🛑 Fifteen files, a project board and a required reviewer.
✅ "Small size, private: README, `.gitignore`, `.gitattributes`, the script and `tests/`. ⚠ The free plan can't lock `main` on a private repo. Here are the four settings to click."

## Guardrails
- 🛑 Ask before you create a repo, make one public, change a setting, delete a branch, or post on a public repo, unless the user asked for exactly that.
- 🛑 Never loosen a check or skip a test to get a green mark.
- ⚠ GitHub's limits and prices change. Check the current page before you quote one, and give the date.
