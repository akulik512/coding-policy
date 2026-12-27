---
alwaysApply: true
---

# Language Diagnostics

## Required Read

- Before configuring diagnostics or their CI gate, enabling the gate on an unchecked tree, or suppressing a finding, read `skills/coding-contracts/references/code/language-diagnostics.md` in full.

## Boundary

- Use the project's language diagnostics as you work. Add another engine only by consensus.
- Fix findings or suppress one inline with a stated cause. Never silence a whole file.
- CI gates at zero findings before tests. Run that gate before handing off code.
