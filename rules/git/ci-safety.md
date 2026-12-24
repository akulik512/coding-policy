---
alwaysApply: true
---

# CI Safety

## Required Read

- Read named sections of `skills/coding-contracts/references/git/ci-safety.md` before acting.
- CI configuration changes → `Hands Off CI Config` and `Install, Don't Skip`.
- Failing tests → `Never Skip Tests`.
- Pushes, PR review reads, review handling and merges → `Always Watch CI`.
- Edits to agent instruction or prompt files → `Protected Branches`.
- Diagnosing queued checks with no Actions run → `Checks Not Starting`.

## Branches and Commits

- Name branches `<type>/<description>` in lowercase with hyphens.
- Use `<type>-<issue-number>` only where existing branches follow that pattern.
- Flag branch naming only before a PR exists.
- Never add CI-skip markers such as `[skip ci]`.
- Use PRs for default and protected branches.

## CI and Review

- Keep CI changes within authorized scope.
- Never disable or skip failing tests.
- Never bypass a review gate.

## Always Watch CI

- Watch every push to its required terminal gates.
- Watch a PR to merge through the `release` skill.
- Confirm each required publication before reporting a release confirmed.
