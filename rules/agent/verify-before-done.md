---
alwaysApply: true
description: Done means a shown passing run — execute the thing, show the output, report it faithfully
---

# Verify Before Done

## Required Read

- Before choosing the proof for a change or reporting a failure, a skipped step or a partial result, read `skills/coding-contracts/references/agent/verify-before-done.md` in full.

## Boundary

- Done means a shown passing run of the command that proves the change.
- Without one the task is in progress. Name what has not run, and where it can run.
- Report failures verbatim, skipped steps as skipped and partial results as partial.
- Never invent a PR URL, a CI result, a run id or a registry state.
- Show a bug fix or new guard failing without the change, then passing with it.
