---
alwaysApply: true
---

# Commit Conventions

## Required Read

- Before writing a commit or a PR title or body, read `skills/coding-contracts/references/git/commit-conventions.md` in full.

## Boundary

- Commit subjects and PR titles use `<type>(<scope>): <imperative summary>`.
- One logical change per commit. Stage only the files it intends.
- No agent attribution: no agent `Co-Authored-By` trailer, `Generated with` line or robot emoji. Strip any that a tool adds.
- Merge only after CI passes.
