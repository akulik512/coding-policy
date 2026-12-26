---
alwaysApply: true
---

# Review Severity

## Required Read

- Before writing review findings, grading a finding, re-reviewing, or acting on review feedback, read `skills/coding-contracts/references/git/review-severity.md` in full.

## Boundary

- Prefix every finding `[defect]`, `[policy mismatch]` or `[optional hardening]`, with its evidence.
- Block only substantiated material defects, tests concealing them and binding policy mismatches. Hardening and presentation are advisory.
- Blockers require `CHANGES_REQUESTED`. Otherwise use `APPROVED` or `COMMENTED`.
- Reviewers cannot waive policy. A rule changes only through its own reviewed release.
- Never require a push, review round, issue or PR for an advisory.
