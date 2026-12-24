# Skill Authoring

## Frontmatter

- Required fields: `name` and `description`.
- Write `description` for the agent, not for people: it is how the agent finds the skill. Say what the skill does and list the phrases that should trigger it.
- Other fields depend on the agent. Keep fields you do not recognize; do not delete them.

## Name

- The agent finds and calls a skill by its `name`, not by its directory.
- Before choosing a name, check the agent's built-in commands and the skills already installed in the project. A skill whose name matches a built-in command can be hidden by it: the agent never sees the skill and runs the built-in instead.
- Use a short lowercase name with hyphens that says what the skill does.

## Title and Preamble

- Start the body with an `# H1` title naming the skill.
- The first line after the title declares the execution mode, so the agent does not run steps in parallel or improvise.
- Sequential workflow (default): `Process the steps in order. Do not skip ahead.`
- Action router, where the agent picks one of several actions by the user's intent: `This skill is an action router. Pick the step that matches the user's intent and run only that step. Do not run other steps; do not run steps in parallel.` List the actions in `description` so the agent can match the intent.

## Steps

- Use flat numbered headings with a descriptive title: `## Step 1 — Verify Readiness`, `## Step 2 — Open the Pull Request`.
- The same numbering serves action routers, where each step is one alternative action.
- No decimals and no sub-steps. When you insert a step, renumber the steps after it.
- One step is one action. If a step's title joins two verbs with "and" or "&", such as "Build and Deploy", split it. The body may list several tasks that serve that one action.
- In an action router, say explicitly when one step chains to another. By default the agent runs only the chosen step and finishes.

## Step Continuity

- By default a step hands over to the next one immediately; it never pauses to wait for the user unless the step is a deliberate approval gate.
- State each handover explicitly: "Proceed to Step N". Do not rely on reading order.
- If a step can legitimately end the skill, say so: "Finish here."
- If a step can legitimately produce no output, say so: "If nothing is found, continue silently."

## Keep Skills Compact

- `SKILL.md` is the execution plan, not a reference manual.
- Move long reference material, such as prompts, lookup tables and long examples, into separate files in the skill directory, for example `references/`.
- Name those files by their path relative to the skill directory.

## Calls Between Skills and Rules

- Call another skill by its `name` in the agent's skill-invocation form, never by a vague prose reference.
- Never call a rule as a skill. Rules are loaded automatically; refer to a rule by its ID, such as "the `review-severity` rule".

## Scripts

- A deterministic operation the agent would otherwise copy from a code block belongs in an executable script in the skill directory.
- Name the script by its path relative to the skill directory and state its input and output in the step that runs it.

## Manifest

- When the skill ships in an ACR package, declare it in `agent-plugin.yaml` under `artifacts.skills` with an `id` and the path of the skill directory. Use only fields from the ACR manifest reference.
- The whole directory is one artifact: `SKILL.md` together with its references, scripts and assets.
- Run `acr validate .` after every change.
