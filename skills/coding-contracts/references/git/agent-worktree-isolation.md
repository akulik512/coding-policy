# Agent Worktree Isolation

## When to Isolate

- Isolate a task that writes to the repository and may run at the same time as another agent: branch work, file edits, scripted refactors, dependency upgrades, releases.
- Read-only inspection of the shared checkout needs no worktree: reading and searching files, `git status`, `git log`, `git diff`.
- Isolation becomes required at the first write: a file edit, a command with side effects or a new branch.
- Inspection that turns into "let me fix this one thing" isolates first and makes the fix inside the worktree.
- A single agent on a single machine may use worktrees but does not have to.

## How to Isolate

- A worktree is an extra working tree made with `git worktree add`. It has its own branch and shares the repository's object store.
- New branch: `git worktree add -b <task-branch> ../<repo>-<task>`.
- Existing branch: `git worktree add ../<repo>-<task> <branch>`.
- Move into the worktree before the first write.
- If the agent has its own worktree tool, use it. The rules here still apply.

## Cleanup

- A worktree ends when its branch is merged or the task is abandoned.
- The agent that created a worktree removes it.
- After a merge, follow this order:
  1. Return to the base checkout.
  2. Fast-forward the base branch.
  3. Check the worktree for a lock with `git worktree list --porcelain`. A locked worktree has a `locked` line.
  4. Remove the worktree with `git worktree remove <path>`.
  5. Delete the local branch with `git branch -d <branch>`.
- Remove the worktree before deleting its branch.
- Never remove a worktree directory with `rm -rf`. Never use `--force` on `git worktree remove` or `-D` on `git branch`.
- A worktree with uncommitted changes or commits the remote lacks is reported, never removed.
- Leave no entries of your own in `git worktree list`.

## Locked Worktree

- Narrow exception for a locked worktree in the post-merge order.
- Preconditions:
  1. The worktree's branch is merged.
  2. `git worktree list --porcelain` shows a `locked` line for it.
- Skip steps 4 and 5 for it. Never unlock it or force its removal.
- Report its path, its branch and the lock reason, or "no reason supplied", as left to the lock holder.
- The merge still counts as delivered.
- Every unlocked worktree follows the post-merge order.
