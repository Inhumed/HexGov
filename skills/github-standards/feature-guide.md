# Which GitHub feature, and when

Read when the user asks what a feature is for or which one to use. Give the one that fits, in plain words, not the whole table.

| Feature | In plain words | Use it when | Skip it when |
|---|---|---|---|
| Issue | A note about one problem or idea | Something is still open when you stop | You are fixing it right now |
| Labels | Colored tags on issues | You need to filter. Start with `bug`, `idea` and `question` | You have fewer than about ten issues |
| Milestone | A group of issues for one goal | Several issues must be done for one release | There is no release planned |
| Projects board | Columns of issues from any repo | Work spans several repos | One repo's issue list is easy to read |
| Pull request | A proposed change to look over before it counts | Every change to `main` | Never. It also gives a person working alone a second look |
| Draft pull request | A change that isn't ready | You want tests to run early | The change is finished |
| Actions | GitHub runs your tests for you | The repo has tests | The repo has only notes |
| Release | A named version people can download | Someone installs it | Only you use the latest files |
| Template repository | A starting copy for new repos | You have set up three or more alike | Before that. It copies files, not settings |
| Wiki | Pages outside the repo's files | Rarely | Usually. Keep docs in `docs/`, where they change with the code |
| Discussions | A forum | Other people ask questions | You work alone |
| Codespaces | An editor in the browser, on Linux | You are away from your PC | You need Windows PowerShell 5.1 |

## A good issue
One problem each. Title it with what is wrong, and include how to see it, what should happen and what "done" looks like. `Closes #12` in a pull request closes issue 12 on merge. Start from `template-issue.md`, saved as `.github/ISSUE_TEMPLATE/issue.md`.

🛑 `Fix the script`
✅ `Remove-OldDriver skips drivers with a space in the name`
