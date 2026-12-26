# Context Writing Style

## Scope

- Applies to text the agent receives without choosing to open it: rules, agent instruction files such as `AGENTS.md` and `CLAUDE.md`, a skill's `description`, and `SKILL.md` once the skill runs.
- Does not apply to files the agent opens only after a pointer sends it there, such as `references/` files, lookup tables and worked examples.
- The test is how the file is loaded, not which directory holds it.
- The PR description is the archive. It holds the motivation, incidents and worked examples cut from the rule, runs as long as that needs, and is not bound by `What to Cut` or `Structure`.
- A list or quoted literal that names a forbidden word is not a use of it.

## What to Cut

- Logical connectives signal an explanation: therefore, however, because, since, thus, consequently, moreover, although, despite, as a result, in order to. Cut the whole clause they introduce and move it to the PR description.
- A dash, colon or semicolon that attaches the same justifying clause is the same violation.
- Noise intensifiers: very, extremely, quite, really, fully, exactly, precisely, narrowly, completely. Keep one only when it carries a constraint, such as "sum to exactly 100".
- Restatements and hedges of what the rule already says.
- Text explaining why the rule exists.
- Incidents, dates of outages and worked examples that trace a case through the rule.
- The relationship between rules: name the other rule by its ID and stop.
- Pointers such as "see PR #12" left after cutting an incident. A rule stands alone.

## What to Keep

- File paths, command names, flags, version numbers, dates, function names, environment variables and error codes.
- Constraint words: required, optional, mandatory, forbidden, deprecated.
- Every precondition of an exception, in the rule or in the reference its Required Read names.
- Anti-patterns as their own bullets: "X does not qualify" is rule content.

## Structure

- One directive per bullet.
- An exception starts with "Narrow exception for X.", lists its preconditions as a numbered list and ends with one line saying every other case follows the rule.
- Never chain preconditions in one sentence with "; and ...; and ...".
- One concept per rule: at most six H2 sections and about 40 lines. A rule that covers several aspects of one area may run longer. Move the rest to the rule's reference.
- At most one parenthetical per sentence. Literal syntax such as `print()` does not count.
- A Required Read section never restates the `required-read` rule.
- Active voice, present tense.

## Review

- Wording and length are judgment, not checks.
- Style findings are advisory under the `review-severity` rule.
- Lost binding content or a broken exception blocks.

## Reading the Archive

- The PRs that changed a rule hold the reasons cut from its body. Find them with `git log` on the rule file or the PR number on its `CHANGELOG.md` entry.
- Read them before judging an edge case, debugging an unexpected directive or deciding whether a rule still matches reality.
- A rule without its rationale is not incomplete.
