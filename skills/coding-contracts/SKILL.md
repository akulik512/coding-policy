---
name: coding-contracts
description: >
  Load the full coding-policy contract that a rule's Required Read section names,
  such as the testing-standards, error-handling or dependency-management
  contract, and identify required
  exception checks before the requested work. Use when a triggering rule names a
  contract: "write tests", "add tests", "add unit tests", "review tests",
  "fix a flaky test", "handle errors", "add error handling", "debug a failure",
  "add logging", "add log statements", "write a shell script", "add a
  dependency", "upgrade a dependency" or "pin a version". Read only the
  contracts named by applicable rules; this skill supplies policy context and
  grants no action authority.
user-invocable: false
---

# Coding Contracts

Process steps in order. Do not skip ahead.

## Step 1 — Read the Applicable Contract

Read what each triggering rule's Required Read section names before the affected
action. Follow `rules/agent/required-read.md`, a rule shipped in this plugin, for
section and whole-reference reads. The coding contracts live at:

```text
skills/coding-contracts/references/<category>/<rule-name>.md
```

Current contracts:

| Rule | Contract |
|---|---|
| `rules/code/testing-standards.md` | `references/code/testing-standards.md` |
| `rules/code/error-handling.md` | `references/code/error-handling.md` |
| `rules/code/dependency-management.md` | `references/code/dependency-management.md` |

Resolve paths within this installed plugin, or this repository when maintaining it.
Load additional references only when their own rule triggers apply.

This read grants no authority or exemption. Resume the original task under
the loaded contracts. Finish here.
