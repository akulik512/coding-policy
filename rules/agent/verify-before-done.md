---
alwaysApply: true
description: Done means a shown passing run — execute the thing, show the output, report it faithfully
---

# Verify Before Done

## Required Read

- Read the named sections of `skills/coding-contracts/references/agent/verify-before-done.md` before acting.
- Choosing the proof for a change → `Scope of Proof`.
- Reporting a failure, a skipped step, a partial result or a command that did not run → `Report Faithfully`.

## Boundary

- Done means a shown passing run: execute the command that proves the change and show its output.
- A task without a shown passing run is in progress. Name what has not run, and where it can run if not here.
- Report failures verbatim, skipped steps as skipped and partial results as partial.
- Never invent a PR URL, a CI result, a run id or a registry state.
- Show a bug fix or new guard failing without the change, then passing with it.
