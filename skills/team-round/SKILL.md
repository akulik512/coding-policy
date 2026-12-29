---
name: team-round
description: >
  Take one GitHub issue through a team round in Rex: check its acceptance
  criteria, prepare a task worktree, have a one-shot developer agent write the
  change in its own Rex window, check it, then hand it to the release skill
  for independent review, the pull request and merge only after the user's
  explicit approval. Use when the user asks to "take #42", "work on issue
  42", "run a round on #42" or "give #42 to the team". Requires Rex.
---

# Team Round

Process the steps in order. Do not skip ahead.

You are the lead. You never write the change yourself: the developer does, in its worktree. You stay in the main checkout and only read there.

## Step 1 — Check Preconditions

- The user named one issue of the current repository.
- You are inside Rex: `REX_BLOCK` is set and `rex` runs. Otherwise tell the user that a team round needs Rex, offer the `release` skill for work they do with you directly, and finish here.
- `gh auth status` succeeds and `claude` is installed. If one is missing, give the user the command to fix it under the `environment-changes` rule and finish here.
- If you were started as a developer worker, inside a task worktree, finish here: workers never run rounds.
- Proceed to Step 2.

## Step 2 — Read the Issue

- Read the issue with `gh issue view <n> --json number,title,body,state,url`.
- It must be open and carry numbered acceptance criteria that can be checked.
- Read the criteria against each other and against the description. Two criteria that cannot both hold, or a criterion whose expected result does not follow from the code or the stated inputs, is a contradiction.
- If the criteria are missing, unclear or contradictory, tell the user exactly what to add or change in the issue, and finish here. Do not start the round on a guess.
- Proceed to Step 3.

## Step 3 — Prepare the Worktree

- Name the task branch under the `ci-safety` rule, with the issue number after the type, such as `fix/42-csv-timeout`.
- Run from the main checkout:

  ```
  scripts/prepare-worktree.sh <issue> <branch>
  ```

  - Exit 0: stdout is `{"worktree", "branch", "base", "base_sha"}`. The worktree has the project's agent rules installed and `.round/` excluded from git.
  - Exit 1 or 2: stderr says what failed. Tell the user and finish here.
  - Inputs, outputs and side effects: see the header comment of `scripts/prepare-worktree.sh`.
- Read the project's CI configuration and note the exact commands it runs for tests, linters and diagnostics.
- Proceed to Step 4.

## Step 4 — Write the Developer Brief

- Write `.round/brief-dev-<round>.md` in the worktree from the template in `references/brief-dev.md`. Round 1 is the first developer round.
- Quote the issue verbatim. List the CI commands from Step 3 as the checks to run.
- From round 2 on, add the blocking findings or failed checks to fix, verbatim with their evidence, and the findings you declined.
- Proceed to Step 5.

## Step 5 — Run the Developer

- Run:

  ```
  scripts/run-dev.sh <worktree> <round> [<permission rule>...]
  ```

  - Pass a Claude Code permission rule for each CI command the developer must run, such as `'Bash(npm test:*)'`.
  - It blocks until the developer exits, usually for minutes. Run it in the background if your tool limits command time.
  - Exit 0: stdout is `{"exit", "head", "commits", "clean", "report", "log"}`.
  - Exit 3: stdout is `{"unavailable": "<reason>"}`. Tell the user and finish here.
  - Exit 1 or 2: stderr says what failed. Tell the user and finish here.
  - Inputs, outputs, side effects and the developer's limits: see the header comment of `scripts/run-dev.sh`.
- If `exit` is nonzero, `commits` is 0 or `report` is null, copy the brief to the next round's file and run it once more. This retry is not a fix round. If it fails too, show the user the log and finish here.
- Proceed to Step 6.

## Step 6 — Check the Candidate

- In the worktree, run the CI commands from Step 3 yourself, exactly as CI runs them. All must pass.
- Read the developer's report. Check each acceptance criterion against the code and, where you can, by running it. A claim without evidence is not met.
- Check the new commits under the `commit-conventions` rule.
- If something fails or a criterion is not met, write the next brief with what failed (Step 4) and return to Step 5. This is a fix round.
- Proceed to Step 7.

## Step 7 — Hand Over to Release

- Run the `release` skill from its Step 1 in the worktree, with these changes:
  - Step 1: the checks of Step 6 count; do not rerun them unless the head moved.
  - Step 2 and Step 4: never fix a blocking finding yourself. Write the next brief with the findings (Step 4 of this skill), run the developer (Step 5), check the candidate (Step 6) and run the next review round on the new head.
  - Step 3: the PR body adds `Closes #<issue>` and a table with each acceptance criterion and its evidence.
- At most two fix rounds count across Steps 6 and 7. When a third would be needed, stop and show the user the open findings with the evidence on both sides.
- Merge and release only on the user's explicit yes, as the `release` skill requires. After the merge, the `release` skill removes the worktree under the `agent-worktree-isolation` rule.
- Finish here.
