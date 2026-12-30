# coding-policy

An [ACR](https://context.supply/) package of rules and skills for AI coding agents.

**Status:** 1.1.1.

## Contents

| Type | Name | Purpose |
|------|------|---------|
| Rule | `rules/git/commit-conventions.md` | Commit message style, one change per commit, no AI attribution, PR conventions |
| Rule | `rules/git/sync-before-work.md` | Fetch first and start from the current remote default or the ref the task names |
| Rule | `rules/git/ci-safety.md` | Branch naming, no `[skip ci]`, never disable failing tests, CI changes only in scope, watch CI to the end |
| Rule | `rules/git/review-severity.md` | Label findings `[defect]`, `[policy mismatch]` or `[optional hardening]` with evidence; only substantiated material problems block a merge |
| Rule | `rules/git/reviewer-feedback-reading.md` | Read every review body and inline comment in full before acting or merging; states and counts are not the text |
| Rule | `rules/git/agent-worktree-isolation.md` | Writes that may run alongside another agent go in a separate git worktree; remove only your own worktree after the merge, never a locked one |
| Rule | `rules/agent/required-read.md` | A rule's Required Read reference binds as part of the rule |
| Rule | `rules/code/boy-scout.md` | Fix in-task defects; mention unrelated findings once instead of expanding the task |
| Rule | `rules/code/simplicity.md` | KISS and YAGNI: solve today's need, nothing without a current caller |
| Rule | `rules/agent/verify-before-done.md` | Done means a shown passing run, reported faithfully |
| Rule | `rules/agent/response-clarity.md` | Lead with the answer, show the outcome, report errors plainly, confirm destructive actions |
| Rule | `rules/agent/external-repo-contributions.md` | No issues, PRs, comments or reactions in repositories you do not own without explicit permission |
| Rule | `rules/code/testing-standards.md` | Coverage, outcome assertions, deterministic and independent tests |
| Rule | `rules/code/error-handling.md` | Specific exceptions, no silent failures, actionable messages |
| Rule | `rules/code/no-secrets.md` | No committed or logged secrets; `.env.example`; pre-commit secret scan |
| Rule | `rules/code/code-formatting.md` | Use the project's formatter and linter; formatting in its own commit |
| Rule | `rules/code/file-hygiene.md` | `.gitignore`, no generated files in git, lock files committed, stdout/stderr and exit codes |
| Rule | `rules/code/documentation.md` | Update docs and comments a change makes stale in the same PR; short comments, no narration; stale docs block, wording is advisory |
| Rule | `rules/code/architecture-decisions.md` | Record a decision later work must honor as a numbered ADR in `docs/adr/` in the same PR; supersede, never rewrite, an accepted one |
| Rule | `rules/code/cross-boundary-changes.md` | Before changing a shared contract, state producer, writers, consumers and verification; resolve compatibility; ship the contract with its consumers, migration and tests; build one component at a time |
| Rule | `rules/code/dependency-management.md` | Stdlib first, declare and pin dependencies, renewal for every pin, no vendoring; carve-outs in the contract |
| Rule | `rules/code/language-diagnostics.md` | Use the project's language server; fix findings or suppress inline with a cause; gate CI at zero findings |
| Rule | `rules/agent/hook-action-reporting.md` | How to report ACR's session-start freshness findings; never change pins in response |
| Rule | `rules/agent/environment-changes.md` | No dotfile edits or global version changes; a machine install only after a yes; report missing tools with the install command; state package, version and rejected stdlib alternative before a new dependency |
| Rule | `rules/agent/skill-authoring.md` | How to write a skill: frontmatter, a name no built-in command uses, flat numbered steps, compact `SKILL.md`; applies only to skill files |
| Rule | `rules/agent/context-writing-style.md` | Keep rules, skills and agent instructions short: cut explanations to the PR description, keep every constraint; applies only to those files |
| Rule | `rules/agent/script-delegation.md` | Reusable deterministic logic in executable scripts with JSON output, reasoning with the model, no regex for meaning; applies only to skills and scripts |
| Rule | `rules/agent/script-as-black-box.md` | A skill describes a script's inputs, outputs and failures, never its thresholds or conditions; applies only to skill files |
| Hook | `hooks/git-sync.sh` | At session start: fetch `origin`, fast-forward a clean default branch that is checked out and behind, report every other state |
| Skill | `skills/coding-contracts` | Full contracts behind the short rules, read on demand from `references/` |
| Skill | `skills/release` | Readiness, independent local review by a separate agent (a one-shot Codex reviewer in a Rex window when Rex and `codex` are available), PR, CI watch, then merge and release only after your approval |
| Skill | `skills/team-round` | In Rex: take one GitHub issue with numbered acceptance criteria, have a one-shot developer agent write it in a task worktree, check it, then hand it to `release` for review and PR; before merge, propose a recorded decision or rule for each review finding that repeats; merge and each proposal wait for your approval |

## Scope

This package is **language-agnostic**. It contains only guidance that holds for
any language and any stack.

Anything specific to a language, framework or project (for example Java,
Spring, or one service's conventions) does **not** belong here. It lives in
that project itself: in its `AGENTS.md` and its local rules.

## Installation

```sh
acr install akulik512/coding-policy
```

This tracks the latest release: ACR adds a session-start hook to the project
that updates the package when a newer release appears. To fix a version
instead, use `acr install akulik512/coding-policy@vX.Y.Z --pin`.

## Rules and references

Some rules are short routers. Their `Required Read` section names a reference
in `skills/coding-contracts/references/<category>/<rule>.md`, which holds the full
contract and its exceptions. The agent reads it only when the task triggers
it, so the references do not take context in every session.
The `required-read` rule makes such a reference binding.

## Structure

```text
agent-plugin.yaml           Package manifest: name, version, description, artifacts
rules/                      Rules: Markdown files loaded into the agent's context
  code/                     How to write code: tests, errors, simplicity
  git/                      Commits, branches, pull requests
  agent/                    How the agent works and reports
skills/                     Skills: one directory per skill, each with a SKILL.md
hooks/                      Hooks: scripts ACR registers with the agent
tests/                      Tests for the hooks and skill scripts
evals/                      Eval scenarios for the rules; not shipped
scripts/run-evals.sh        Runs the eval scenarios
scripts/check-realization.sh  Checks the package realizes for every agent
AGENTS.md                   Instructions for agents working on this repository
CHANGELOG.md                Version history
```

## Development

Validate the manifest and the files it publishes:

```sh
acr validate .
```

Before tagging, check that every agent ACR publishes for can realize the
package; it prints the size of the realized instruction files:

```sh
scripts/check-realization.sh
```

Publish a release from a clean checkout whose `HEAD` carries the tag
`vX.Y.Z` matching `version` in `agent-plugin.yaml`:

```sh
acr publish
```

Run the tests for the hooks and skill scripts:

```sh
bash tests/git-sync.sh
bash tests/rex-review.sh
bash tests/prepare-worktree.sh
bash tests/run-dev.sh
```

### Evals

Each scenario under `evals/` installs the package from this checkout into a
fresh copy of `evals/fixture`, with a local bare `origin` and no network. It
runs a headless Claude Code session on the scenario's task and checks the
result with the scenario's `check.sh`:

```sh
scripts/run-evals.sh                      # all scenarios
scripts/run-evals.sh main-dirty fetch-failure
scripts/run-evals.sh --model sonnet       # a cheaper model
scripts/run-evals.sh --no-agent           # every scenario must FAIL
```

Each scenario is one agent session and costs about $0.25 to $0.70 on Opus.
The runner prints the cost per scenario and keeps every run directory for
reading. The release flow, which opens a real pull request, is not covered.
`rex-review` runs only its local review step and needs Rex and a signed-in
`codex`: run it from a Rex terminal; it opens a Codex reviewer window.
