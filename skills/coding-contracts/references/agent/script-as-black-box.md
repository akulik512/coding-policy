# Script as Black Box

## Principle

- The skill describes the script's contract: required inputs, output shape, exit codes, side effects and any text the script emits for posting as is.
- The skill does not restate the script's internal logic: thresholds, conditions, formulas, allowlists, source lists or filter rules.
- The script is the source of truth. The skill points at it.
- Name scripts as the `skill-authoring` rule requires.

## What a Skill Does Not Restate

- Numeric thresholds, multipliers, percentages and time windows.
- Conditions such as `failures >= 1 and retries == 0`.
- Allowlists, blocklists, source lists and per-source rules.
- Formulas and computed values.
- Why a constant has its value. That belongs in the script's header comment or the PR description.

## What a Skill Does Carry

- Required inputs and output shape.
- Exit codes and error conditions.
- Conditions that change the skill's flow, such as "no previous snapshot means no result".
- Text the script emits for posting as is, shown as a template.

## How to Reference

- Name the file and a place inside it: constants at the top, a function name or the header comment.
- Example: `see scripts/check.sh: argument contract and filter rules in the header comment`.
- Reference each concept once across all of a skill's files.
- Put the reference in the file closest to where the agent reads the contract, and point to it from the others.
