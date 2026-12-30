---
name: release
description: >
  Ship finished work on GitHub: readiness checks, an independent local review
  by a separate reviewer agent, push, pull request, CI watch, feedback fixes,
  then merge and release only after the user's explicit approval. Use when the
  user asks to "ship this", "open a PR", "create a pull request", "send this
  for review", "merge it" or "release it". Never merges or releases without
  that approval.
---

# Release

Process the steps in order. Do not skip ahead.

## Step 1 — Readiness

- Work on a feature branch, never on the default branch. Name it under the `ci-safety` rule.
- Sync with the base branch under the `sync-before-work` rule.
- Run the project's tests, linters and diagnostics. All must pass.
- Self-audit the diff against every rule whose domain covers the touched files.
- If the project versions its releases, bump the version and changelog in this branch following the project's own convention. Choose the semver part from the change.
- Commit under the `commit-conventions` rule.
- Fix anything that fails before Step 2.
- Proceed to Step 2.

## Step 2 — Local Review

- If you are not Codex, run the round as a one-shot Codex reviewer in a Rex window:

  ```
  scripts/rex-review.sh [--task <task>] <base> <head> <round> [<previous>]
  ```

  - Run it from the root of the checkout under review. When the change implements a task, such as an issue, `<task>` is a file with its text and acceptance criteria. From round two on, `<previous>` is a file with the previous findings and your disposition of each.
  - It blocks until the reviewer exits, usually for minutes. Run it in the background if your tool limits command time.
  - Exit 0: stdout is the verdict, JSON with `sha`, `verdict` (`approve` or `changes-requested`) and `findings`, each with `tag`, `blocking`, `file`, `line`, `finding`, `evidence` and `remedy`.
  - Exit 3: stdout is `{"unavailable": "<reason>"}`, such as not running inside Rex or Codex not installed. Use the fallback below.
  - Exit 1: the reviewer failed, or returned no verdict for the head commit or one that contradicts its findings; stderr names its log. Tell the user, then use the fallback below.
  - Inputs, outputs and side effects: see the header comment of `scripts/rex-review.sh`.
- Fallback, and when you are Codex: start a reviewer as a separate agent with fresh context, such as a subagent. Give it the prompt in `references/reviewer.md`, the base and head commits, the review round, and the task when there is one. On round two and later, also give it the previous findings and your disposition of each.
- If your agent cannot start a separate agent, tell the user and ask how to proceed. A review in your own context is not independent.
- Read every finding in full and act on it under the `review-severity` rule:
  - Real blocker → fix it, commit and run the next round.
  - Unsupported blocker → decline it with concrete evidence and run the next round with that evidence.
  - Advisory → fold it in only as that rule allows; list the rest in the PR body.
- If the reviewer still blocks a finding you declined, stop and show the user both sides. Do not loop.
- When the reviewer returns `APPROVED`, or the verdict `approve` from the script, proceed to Step 3.

## Step 3 — Pull Request

- Push the branch to `origin` and open the PR in the origin repository with `gh pr create --repo <owner>/<name>`.
- Title: `<type>(<scope>): <imperative summary>`.
- Body:

  ```
  ## Summary
  - <what changed and why, 1-3 bullets>

  ## Test plan
  - [x] <checks run in Step 1>

  ## Local review
  - <rounds, verdict, open advisories>
  ```

- Add `Closes #<n>` for each issue the PR resolves.
- Proceed to Step 4.

## Step 4 — Watch CI and Reviews

- Watch checks to a terminal state under the `ci-safety` rule, for example with `gh pr checks <n> --watch --interval 30`.
- If the repository has no checks, say so and continue.
- Read every review and comment from people and bots on the PR under the `reviewer-feedback-reading` rule. GitHub returns 30 items per page by default, so call `gh api` with `--paginate`.
- Fix failures and blocking feedback, push and re-run the local review on the new commits (Step 2), then return to this step.
- Reply to each blocking comment with the fix commit or the evidence for declining it.
- When checks are green and no blocking feedback is open, proceed to Step 5.

## Step 5 — Approval Gate

- Report to the user: the PR link, CI result, local review verdict, other reviews, open advisories, and the release you would make (version and channel, or "no release").
- Ask one question: merge and release this PR?
- Merge and release only on an explicit yes for this PR. Any push after the yes requires a new yes.
- Use the merge method the repository allows and has used before. If several fit and history does not decide, ask in the same question.
- On an explicit yes, proceed to Step 6. Otherwise, finish here.

## Step 6 — Merge the Pull Request

- Merge with `gh pr merge <n>` and the chosen method. Verify the merge commit is on the base branch.
- Delete the merged branch locally and on the remote. If the work ran in a worktree, remove it first under the `agent-worktree-isolation` rule.
- Proceed to Step 7.

## Step 7 — Publish the Release

- If the approved plan was "no release", report the merged PR and finish here.
- Release through the project's established path: its release docs, release workflows, or its tag and release history. If the project has none, report that and ask before creating one.
- Watch release workflows to a terminal state. Confirm the release exists where its consumers install it before reporting it done.
- Report the merged PR, the released version and where it was confirmed. Finish here.
