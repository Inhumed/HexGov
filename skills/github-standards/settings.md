# Repo settings, step by step

Read when setting up a repo or fixing its settings. Steps 5 to 7 use the names in GitHub's docs, checked December 2026. ⚠ The other menu names are not yet confirmed on screen. If one has moved, say so instead of guessing.

## Every repo
1. **Description and topics:** on the repo's main page, click the gear beside **About**.
2. **Old branches:** Settings > General > Pull Requests > tick **Automatically delete head branches**. It covers future merges only. Before deleting an existing branch, confirm it holds nothing that `main` lacks.
3. **Unused tabs:** Settings > General > Features > untick **Wikis**, and **Projects** if there is no board. Keep **Issues** on.
4. **Workflow permission:** Settings > Actions > General > Workflow permissions > **Read repository contents**.

## Public repos
5. **Protect `main`:** Settings > Rules > Rulesets > New branch ruleset.
   - Enforcement: **Active**. Target: the default branch.
   - Tick **Restrict deletions**, **Block force pushes** and **Require a pull request before merging**, with required approvals at **0**.
   - Add **Require status checks to pass before merging** only after the test workflow has passed once, and pick its job name.
   - Leave the bypass list empty, so the rule covers the owner too.
6. **Security:** Settings > Advanced Security > turn on Dependabot alerts, secret scanning and push protection. Turn on private vulnerability reporting if other people install it.
7. **Link preview:** Settings > General > Social preview > Edit > upload the banner. GitHub doesn't take it from the repo's files.

## Private repos on the free plan
- Rulesets, secret scanning and environment secrets aren't available. Scan the staged diff by hand (`git-standards`, rule 4).

## The account, once
- Two-factor sign-in on, with the recovery codes saved.
- Settings > Emails: keep the email address private, and block pushes that expose it. Set Git to use the `noreply` address GitHub shows there.
