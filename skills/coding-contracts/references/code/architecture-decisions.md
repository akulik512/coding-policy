# Architecture Decisions

## What Gets a Record

- A change that alters the architecture writes an Architecture Decision Record (ADR) in the same PR
- Architecture means a choice later work must honor: a dependency or framework adopted or dropped, a contract or schema shape, a storage or messaging choice, a boundary between modules or services, a build or deployment topology, a security model
- A bug fix, a refactor that preserves every contract and a feature inside an existing design get no ADR
- When unsure, the change qualifies if reverting it a year later would need an explanation
- A `cross-boundary-changes` map whose compatibility choice constrains future consumers needs an ADR

## Where and How

- ADRs live in `docs/adr/`, one file per decision, named `NNNN-<kebab-title>.md` with a zero-padded number one above the highest existing one
- Each record has, in order, a title and the sections Status, Date, Context, Decision and Consequences:

  ```markdown
  # <Decision title>

  ## Status

  accepted

  ## Date

  YYYY-MM-DD

  ## Context

  The forces and the options considered.

  ## Decision

  What was chosen.

  ## Consequences

  What becomes easier, what becomes harder, what later work must honor.
  ```

- Status is one of `proposed`, `accepted`, `deprecated`, `superseded by NNNN`
- A record that merges with its PR is `accepted`: the user's approval of the PR accepts the decision. Name the ADR in the PR body so the user reviews it
- Use `proposed` only for a record merged before the decision is made
- Keep a record to about a screen. Link a longer analysis instead of inlining it
- Narrow exception for a repository with its own ADR convention
- Preconditions (all required):
  1. The repository already holds ADRs under its own directory, template or tool (`adr-tools`, MADR)
  2. The new record follows that convention in full
  3. The convention still records Context, Decision and Consequences
- Every other repository uses `docs/adr/` and the sections above

## Records Are Immutable

- Never edit an accepted ADR into a different decision
- A reversed or changed decision gets a new ADR that names the one it supersedes
- The superseded ADR's Status becomes `superseded by NNNN`
- Fixing a typo or a broken link is allowed. Changing the Decision is not

## Relationship to Other Rules

- When the project keeps a CHANGELOG, its entry names the ADR. The ADR carries the reasoning
- An undocumented decision found along the way is mentioned once under the `boy-scout` rule, not recorded silently and not ignored
