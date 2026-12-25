# Script Delegation

## Core Principle

- Reusable deterministic logic goes in a script. Everything that needs reasoning stays with the model.
- If the logic is a pure function with known inputs and outputs, it is a script.
- Judgment, synthesis and decisions that depend on context stay in the skill.

## What Belongs in a Script

- Queries, calculations and file parsing.
- JSON normalization, fixed-logic API polling and data transformation.
- Any operation where the same input always gives the same output.

## What Stays With the Model

- Synthesis across several sources and language generation.
- Decisions that need context the input does not carry.
- Open-ended answers that depend on understanding intent.
- Presentation of returned data: headings, grouping and wording. Keep the data and its order unchanged.

## Existing Tools

- Use an existing tool directly for one-off work. Its access checks and workflow still apply.
- New integration code, deterministic multi-step orchestration, parsing, calculations and reusable machine-readable transformations belong in scripts.
- Add a helper script only for a demonstrated error or repeated cost, under the `simplicity` rule.

## The Regex Trap

- Do not declare a task deterministic on a regex hunch.
- If the input has too many edge cases for a reasonable regex, it is not a script task.
- Parsing natural-language dates, extracting meaning from free text and classifying ambiguous input stay with the model.
- A script handles only patterns that can be listed completely.

## Scripts Are Real Files

- A script is an executable file in the skill directory, such as `scripts/check.sh`, not a code block in `SKILL.md` for the agent to copy.
- The skill names the script and runs it. The script does the work.
- A code block in `SKILL.md` shows the command to run, never logic for the agent to reproduce.

## Script Requirements

- Follow the I/O conventions of the `file-hygiene` rule: results to stdout, diagnostics to stderr, a nonzero exit on failure, safe reruns.
- Output that a program or the agent parses or branches on is JSON, not prose.
- A script whose output a person reads as is, such as a Markdown report, prints that document and states the format in its header.
- One script does one thing. Compose scripts instead of building one large script.
