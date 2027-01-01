# Testing on GitHub

Read before adding automatic tests, or when asked what GitHub can test and what it costs. Own machines come first: see `local-testing.md`.

## What each place proves
| Place | Proves | Doesn't prove |
|---|---|---|
| GitHub's Windows machine | Syntax, linter, logic with mocked systems, on Windows PowerShell 5.1 | Anything about your managed PCs. It is Windows Server, with administrator rights and no BMC, Intune or company network |
| GitHub's Linux machine | Python scripts and text checks | Windows behavior |
| Your own test PC | The real install, SYSTEM account, policies and apps | Nothing it wasn't tried on |

🛑 No work, member or customer data on GitHub's machines, and no company PC as a self-hosted runner without IT's approval.

## Rules
1. **`shell: powershell` is 5.1.** The Windows default, `pwsh`, is PowerShell 7 and hides 5.1 problems.
2. **Load Pester 5 by version.** Windows also carries Pester 3.4, which can't run Pester 5 tests.
3. **Name the machine**, such as `windows-2025`, not `windows-latest`, which moves to a new Windows without a change on your side.
4. **Keep the logic in a script** that also runs on your PC, so a failure can be repeated there. The workflow only starts it.
5. **Pin actions to a commit.** Find it with `git ls-remote --tags https://github.com/actions/checkout`, and keep the version in a comment beside it.
6. **Save the allowance:** skip draft pull requests, set a time limit, cancel older runs, Linux for anything that doesn't need Windows. Don't put a `paths` filter on a required check: when it is skipped, the pull request waits forever.

## When it fails
- **Stops after seconds with no steps:** open the run and read its annotation. A billing or spending limit message is the account's problem, not the code's. Often the free allowance is used up. Stop, don't retry, and follow "Never paid minutes" in `local-testing.md`.
- **Shows "skipped" after the pull request is marked ready:** the run belongs to the draft. If marking it ready didn't start a new one, the next push will. Re-running the skipped one doesn't help, because it remembers the draft.
- **Passes on PowerShell 7, fails on 5.1 with `RemoteException`:** with `$ErrorActionPreference = 'Stop'`, 5.1 throws when `2>&1` catches a program's error text. Set it to `'Continue'` around that one call, and still check `$LASTEXITCODE`.
- **A test fails:** switch to `troubleshooting`. Never skip the test.

## Cost, checked 2026-12-31 (recheck before quoting)
- Public repos: standard machines are free.
- Private repos on GitHub Free: $12 of use a month, about 1,200 Windows minutes at $0.010 or 2,000 Linux minutes. Older guides say 2,000 minutes for everything.
- No payment method on file: GitHub stops running jobs when the allowance is used up. With one on file, use beyond it is billed, so the owner sets the Actions budget to $0.
- GitHub says billing periods start on the first of the month, 00:00 UTC. ⚠ It doesn't say so outright for free accounts.
- Source: https://docs.github.com/en/billing/concepts/product-billing/github-actions

## Not worth it for scripts
Deployment environments (approvals before publishing to a live service) and Codespaces (Linux, so no 5.1).
