---
alwaysApply: true
---

# Simplicity

## Required Read

- Before designing a change, adding machinery or reviewing a design, read `skills/coding-contracts/references/code/simplicity.md` in full.

## Boundary

- Solve today's need. Add no option, fallback, abstraction or setting without a current caller or an observed failure.
- Prefer deletion. Remove what the change leaves unused.
- In review, flag machinery without a current need and name the smallest remedy.
- When a rule is the only reason for machinery, ask the owner "Is <rule> still needed? It costs <machinery>."
