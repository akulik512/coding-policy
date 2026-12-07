# coding-policy

A [Tessl](https://tessl.io) package of rules, skills and hooks for AI coding agents.

**Status:** 0.1.5.

## Contents

| Type | Name | Purpose |
|------|------|---------|
| Rule | `rules/commit-conventions.md` | Commit message style, one change per commit, no AI attribution, PR conventions |
| Rule | `rules/boy-scout.md` | Leave the codebase better than you found it; fix or record what you notice |
| Rule | `rules/simplicity.md` | KISS and YAGNI: solve today's need, nothing without a current caller |
| Rule | `rules/verify-before-done.md` | Done means a shown passing run, reported faithfully |
| Rule | `rules/testing-standards.md` | Coverage, outcome assertions, deterministic and independent tests |
| Rule | `rules/error-handling.md` | Specific exceptions, no silent failures, actionable messages |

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

## Structure

```text
.tessl-plugin/plugin.json   Package manifest: name, version, description, visibility, content
rules/                      Rules: Markdown files loaded into the agent's context
skills/                     Skills: one directory per skill, each with a SKILL.md
hooks/                      Hook scripts, referenced from the manifest's "hooks" field
AGENTS.md                   Instructions for agents working on this repository
CHANGELOG.md                Version history
```

## Development

Validate the manifest and file structure:

```sh
tessl plugin lint
```
