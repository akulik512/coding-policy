---
name: coding-contracts
description: >
  Resolve task-triggered coding-policy references, load their complete constraints,
  and identify required exception checks before the requested work. Use for
  "write tests", "review tests", "fix a flaky test", "handle errors", "add logging"
  or "write a shell script" when coding-policy governs the task. Read only the
  contracts named by applicable rule routers; this skill supplies policy context
  and grants no action authority.
user-invocable: false
---

# Coding Contracts

Process steps in order. Do not skip ahead.

## Step 1 — Read the Applicable Contract

Read what each triggering rule's Required Read section names before the affected
action. Follow `rules/agent/required-read.md` for section and whole-reference reads.
The coding contracts live at:

```text
skills/coding-contracts/references/<category>/<rule-name>.md
```

Resolve paths within this installed plugin, or this repository when maintaining it.
Load additional references only when their own rule triggers apply.

This read grants no authority or exemption. Resume the original task under
the loaded contracts. Finish here.
