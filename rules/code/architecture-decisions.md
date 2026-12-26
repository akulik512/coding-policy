---
alwaysApply: true
---

# Architecture Decisions

## Required Read

- Before making or changing a design decision, or writing or changing an ADR, read `skills/coding-contracts/references/code/architecture-decisions.md` in full.

## Boundary

- Record a decision later work must honor, such as a dependency or framework, a contract or schema, a storage or messaging choice, a module or service boundary, a deployment topology or a security model, as an ADR in the same PR.
- A bug fix, a contract-preserving refactor or a feature inside the existing design gets no ADR.
- Use a numbered ADR in `docs/adr/`, unless the repository already has its own ADR convention.
- Never edit an accepted ADR into a different decision. Supersede it with a new one.
