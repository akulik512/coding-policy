# coding-policy

A [Tessl](https://tessl.io) package of rules, skills and hooks for AI coding agents.

**Status:** 0.1.3, not yet published to the Tessl registry.

## Contents

| Type | Name | Purpose |
|------|------|---------|
| Rule | `rules/commit-conventions.md` | Commit message style, one change per commit, no AI attribution, PR conventions |
| Rule | `rules/boy-scout.md` | Leave the codebase better than you found it; fix or record what you notice |

## Scope

This package is **language-agnostic**. It contains only guidance that holds for
any language and any stack.

Anything specific to a language, framework or project (for example Java,
Spring, or one service's conventions) does **not** belong here. It lives in
that project itself: in its `AGENTS.md` and its local rules.

## Installation

Once the package is published:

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
