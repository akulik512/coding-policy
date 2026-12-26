---
alwaysApply: true
---

# Agent Worktree Isolation

## Required Read

- Before writing to a repository another agent may be working in, creating or removing a worktree, keeping the main checkout current, or cleaning up after a merge, read `skills/coding-contracts/references/git/agent-worktree-isolation.md` in full.

## Boundary

- Make writes that may run alongside another agent in a separate git worktree on a task branch.
- Keep inspection of the shared checkout read-only.
- At session start in the main checkout, after the fetch, fast-forward the default branch with `git merge --ff-only` when the checkout is clean and on that branch. Do the same after each merge you land.
- Otherwise report the checkout's branch and its uncommitted or unpushed state. Never reset, stash, switch or discard it.
- Preserve work that is not yours.
- Remove only your own worktree, in the cleanup order of the reference.
- A single agent on a single machine may work without a worktree.
