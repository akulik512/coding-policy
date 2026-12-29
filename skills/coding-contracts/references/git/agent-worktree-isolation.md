# Agent Worktree Isolation

## When to Isolate

- Isolate a task that writes to the repository and may run at the same time as another agent: branch work, file edits, scripted refactors, dependency upgrades, releases.
- Read-only inspection of the shared checkout needs no worktree: reading and searching files, `git status`, `git log`, `git diff`.
- Isolation becomes required at the first write: a file edit, a command with side effects or a new branch.
- Inspection that turns into "let me fix this one thing" isolates first and makes the fix inside the worktree.
- A single agent on a single machine may use worktrees but does not have to.

## Main Checkout

- The session whose working directory is the main checkout owns it.
- At session start and after each merge it lands, the owner fast-forwards the local default branch to the fetched origin default when the checkout is clean and on that branch.
- At session start the `git-sync` hook does this and reports the result as `Session-start status — git sync:`. The owner acts on that status. It fetches and fast-forwards itself only when the status is missing or reports a failed fetch.
- Otherwise the owner reports the checkout's branch and its uncommitted or unpushed state and leaves them in place. It never resets, stashes, switches or discards them on its own authority.
- The owner does not poll for merges by others. Session start and its own merges are enough.
- Other agents change the main checkout only through the safe fast-forward of the `sync-before-work` rule and the post-merge order under Cleanup.
- The owner's own task work follows When to Isolate.
- If the main checkout is on the owner's own task branch, the owner moves that work to a worktree and, when the checkout is clean, returns it to the default branch. Otherwise it reports the state and asks.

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
- A squash or rebase merge leaves the branch's own commits out of the base branch, so `git branch -d` refuses it. Then delete it with `git branch -D <branch>`, but only when `git diff <branch> origin/<base>` is empty after the fetch in step 2, or the pull request from it is merged at the branch tip's commit. Otherwise report the branch and keep it.
- Remove the worktree before deleting its branch.
- Never remove a worktree directory with `rm -rf`. Never use `--force` on `git worktree remove`. Use `-D` on `git branch` only in the squash or rebase case above.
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
