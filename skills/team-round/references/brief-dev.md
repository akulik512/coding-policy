# Developer Brief Template

Write the brief to `.round/brief-dev-<round>.md` in the task worktree. Fill
every `<...>` and drop sections that do not apply. Quote the issue in the
author's words; never replace it with your chosen mechanism.

---

You are the developer for GitHub issue #<number> in <owner>/<name>. You work alone in this worktree; nobody will answer questions, so decide and record your assumptions in the report.

## The issue, in the author's words

### <issue title>

<issue body, verbatim>

## Fixes asked for

<Round 2 and later only. Each blocking finding to fix, verbatim from the
review or the failed check, with its evidence. Say which earlier findings were
declined, so they are not reintroduced.>

## Where to work

- Worktree: <path> (current directory), branch `<branch>`, based on origin/<base> <short SHA>.
- Follow the rules in the project's agent instruction file.
- Checks to run before the last commit, as the project's CI runs them: <commands>.

## Limits

- Change only files in this worktree. Do not touch other checkouts.
- Commit on this branch under the `commit-conventions` rule. Do not push, open pull requests, change remotes or start other agents.
- Do not edit anything under `.round/` except the report below.
- Stop every process you start before you finish.

## What to return

1. One or more commits on `<branch>`. The checks above must pass at the last commit.
2. The file `.round/report-dev-<round>.md`:
   - the head commit SHA;
   - for each acceptance criterion, how it is met, with `path:line` or the test name;
   - for each fix asked for, the commit that fixes it;
   - assumptions you made and anything left undone.
