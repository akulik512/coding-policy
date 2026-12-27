---
alwaysApply: true
---

# CI Safety

## Required Read

- Before changing CI configuration, handling a failing test, pushing, merging, editing agent instruction files, or diagnosing checks that do not start, read `skills/coding-contracts/references/git/ci-safety.md` in full.

## Boundary

- Name branches `<type>/<description>`, lowercase with hyphens.
- Use PRs for default and protected branches. Never add CI-skip markers such as `[skip ci]`.
- Never disable or skip failing tests, or bypass a review gate.
- Watch every push to its required gates. Confirm each publication before reporting a release done.
