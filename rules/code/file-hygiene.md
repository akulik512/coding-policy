---
alwaysApply: true
---

# File Hygiene

- Ignore build output, caches, editor and OS files, and dependency dirs in `.gitignore`.
- Start with a github/gitignore template.
- Do not commit reproducible output.
- If asked to commit reproducible output, say this rule forbids it and ask for confirmation. Commit it only after an explicit yes.
- Commit dependency lock files, not per-machine installer state.
- Send results to stdout and diagnostics to stderr.
- Exit 0 on success and nonzero on failure, with meaningful codes when supported.
- Keep reruns safe when outputs or resources already exist.
