---
alwaysApply: true
---

# Testing Standards

## Required Read

- Before adding a shipped module, writing, changing, reviewing or deleting tests, or diagnosing a flaky test, read `skills/coding-contracts/references/code/testing-standards.md` in full.

## Boundary

- Test every shipped module, following the project's test file naming, unless a carve-out of the reference applies.
- Assert outcomes, not implementation details.
- Use fixed inputs and controlled time, unless a carve-out applies.
- Keep tests independent of order and shared mutable state.
