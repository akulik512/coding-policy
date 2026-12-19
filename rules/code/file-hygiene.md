---
alwaysApply: true
---

# File Hygiene

## .gitignore

- Ignore build output, caches, editor and OS files, and dependency dirs in `.gitignore`.
- Start with a github/gitignore template.

## Generated Files

- Do not commit reproducible output.
- Commit dependency lock files, not per-machine installer state.

## I/O Conventions

- Send results to stdout and diagnostics to stderr.
- Exit 0 on success, nonzero on failure. Use meaningful codes when supported.
- Keep reruns safe when outputs or resources already exist.
