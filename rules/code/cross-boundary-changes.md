---
alwaysApply: true
---

# Cross-Boundary Changes

## Required Read

- Before changing a shared contract, such as an API, a schema, a message or file format, a config key or a public type, or building a task with more than one component, read `skills/coding-contracts/references/code/cross-boundary-changes.md` in full.

## Boundary

- Before the first edit, write the map in a message to the user, one line per boundary: the producer, every writer, every consumer, the contract and the command that verifies it. Repeat the map in the final report.
- Read the instruction files, callers, contract types and tests of every affected module.
- Resolve compatibility explicitly. Never break a consumer silently.
- Ship a contract change with its migration, the matching consumers and their tests.
- Build a multi-component task one component at a time, the contract and its producer first.
- Report every boundary whose verification did not run.
