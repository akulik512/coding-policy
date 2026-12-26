# Cross-Boundary Changes

## Map Before Editing

- A change to a shared contract, such as an API, a schema, a message or file format, a config key or a public type, is a cross-boundary change
- Before editing, map every boundary the change crosses: the producer, each consumer, the contract between them and the command that verifies that boundary
- Read the nearest instruction file (`AGENTS.md`, `CLAUDE.md`) in every affected module, plus the callers, the contract types and the tests
- Write the map in a message to the user before the first edit, one line per boundary, not a design document. Repeat it in the final report, so a reader who sees only the report sees it too
- A consumer the map missed is a finding against the map. Report it; do not absorb it silently
- A new path for an action maps every other writer of the same object. The same change routes each of those writers through the new path or removes it

## Compatibility

- A contract change that could break a consumer resolves compatibility explicitly: version the contract, keep the old shape readable, or migrate the consumers
- When consumers deploy separately, prefer a staged migration over a single cut: accept the new shape, move the consumers, then drop the old shape
- When instruction files of different modules conflict, cite both sides in the reply and ask the user. Never pick one silently

## Decompose Before Building

- Build a task with more than one component, such as a UI and an API, a producer and a consumer, or a schema and its readers, one component at a time, never all at once
- Order the components by dependency: the contract and the side that produces it first, then each consumer
- Build, test and show each component working before the next starts, with the whole task's map in context
- A defect found while integrating is a defect in one component. Isolate it there before touching another
- A single-component task needs no decomposition step

## One Coherent Change

- Implement one coherent change at a time. Unrelated cleanup stays out, under the `boy-scout` rule
- Run the narrow tests of each touched module first, then the integration or repository-wide check
- Report every boundary whose verification did not run and its consequence, under Report Faithfully of the `verify-before-done` rule
- Split the work into several PRs only when the task needs it and the user authorized it
