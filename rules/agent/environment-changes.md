---
alwaysApply: true
---

# Environment Changes

## Required Read

- Before installing software, changing machine configuration, or adding, removing or upgrading a project dependency, read `skills/coding-contracts/references/agent/environment-changes.md` in full.

## Boundary

- Never edit the user's dotfiles or change global tool versions.
- Before any install outside the project, state the exact command and get an explicit yes.
- Report a missing tool with the command that installs it. Do not install it yourself.
- Project-local, gitignored installs that the build makes need no consent.
- Before adding, removing or upgrading a project dependency, state the package, the version and the standard-library alternative you rejected.
- Ask once when the choice is disputed, then proceed with the answer.
- Installs inside a CI job follow the CI runner carve-out of the reference.
