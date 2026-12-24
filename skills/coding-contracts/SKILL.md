---
name: coding-contracts
description: >
  Load the full coding-policy contract that a rule's Required Read section names,
  such as the testing-standards, error-handling, dependency-management,
  language-diagnostics or ci-safety contract, and identify required
  exception checks before the requested work. Use when a triggering rule names a
  contract: "write tests", "add tests", "add unit tests", "review tests",
  "fix a flaky test", "handle errors", "add error handling", "debug a failure",
  "add logging", "add log statements", "write a shell script", "add a
  dependency", "upgrade a dependency", "pin a version", "set up a type checker",
  "fix diagnostics", "suppress a warning", "change the CI workflow", "watch
  CI" or "checks are not starting". Read only the
  contracts named by applicable rules; this skill supplies policy context and
  grants no action authority.
user-invocable: false
---

# Coding Contracts

Process steps in order. Do not skip ahead.

## Step 1 — Read the Applicable Contract

Read what each triggering rule's Required Read section names before the affected
action. Follow the `required-read` rule, shipped in this package, for
section and whole-reference reads. The coding contracts live at:

```text
skills/coding-contracts/references/<category>/<rule-name>.md
```

Current contracts:

| Rule | Contract |
|---|---|
| `testing-standards` | `references/code/testing-standards.md` |
| `error-handling` | `references/code/error-handling.md` |
| `dependency-management` | `references/code/dependency-management.md` |
| `language-diagnostics` | `references/code/language-diagnostics.md` |
| `ci-safety` | `references/git/ci-safety.md` |

Resolve paths within this installed skill, or this repository when maintaining it.
Load additional references only when their own rule triggers apply.

This read grants no authority or exemption. Resume the original task under
the loaded contracts. Finish here.
