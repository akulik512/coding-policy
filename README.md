# coding-policy

A [Tessl](https://tessl.io) package of rules, skills and hooks for AI coding agents.

**Status:** 0.1.12.

## Contents

| Type | Name | Purpose |
|------|------|---------|
| Rule | `rules/git/commit-conventions.md` | Commit message style, one change per commit, no AI attribution, PR conventions |
| Rule | `rules/git/sync-before-work.md` | Fetch first and start from the current remote default or the ref the task names |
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
| Rule | `rules/code/dependency-management.md` | Stdlib first, declare and pin dependencies, renewal for every pin, no vendoring; carve-outs in the contract |
| Rule | `rules/agent/hook-action-reporting.md` | How to report session-start hook findings; never rewrite pins in response |
| Hook | `hooks/session-start.sh` | Claude Code SessionStart: runs `hooks/check-tessl-latest.sh` and delivers its status to the agent |
| Hook | `hooks/check-tessl-latest.sh` | Runs `tessl update --yes`, reports `akulik512/*` versions and flags any not at `latest`. Needs `jq` and the Tessl CLI |
| Skill | `skills/coding-contracts` | Full contracts behind the short rules, read on demand from `references/` |

## Scope

This package is **language-agnostic**. It contains only guidance that holds for
any language and any stack.

Anything specific to a language, framework or project (for example Java,
Spring, or one service's conventions) does **not** belong here. It lives in
that project itself: in its `AGENTS.md` and its local rules.

## Installation

```sh
tessl install akulik512/coding-policy
```

## Rules and references

Some rules are short routers. Their `Required Read` section names a reference
in `skills/coding-contracts/references/<category>/<rule>.md`, which holds the full
contract and its exceptions. The agent reads it only when the task triggers
it, so the references do not take context in every session.
`rules/agent/required-read.md` makes such a reference binding.

## Structure

```text
.tessl-plugin/plugin.json   Package manifest: name, version, description, visibility, content
rules/                      Rules: Markdown files loaded into the agent's context
  code/                     How to write code: tests, errors, simplicity
  git/                      Commits, branches, pull requests
  agent/                    How the agent works and reports
skills/                     Skills: one directory per skill, each with a SKILL.md
hooks/                      Hook scripts, wired through the manifest's "nativeHooks" field
tests/                      Tests for hook scripts; not published
AGENTS.md                   Instructions for agents working on this repository
CHANGELOG.md                Version history
```

## Development

Run the hook tests:

```sh
for t in tests/hooks/test_*.sh; do bash "$t"; done
```

Validate the manifest and file structure:

```sh
tessl plugin lint
```
