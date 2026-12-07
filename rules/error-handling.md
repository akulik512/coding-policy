---
alwaysApply: true
---

# Error Handling

## Exceptions

- Catch specific exception types, never a bare catch-all
- A catch-all belongs only at the outermost process boundary, and it never traps interrupts
- Let unexpected exceptions propagate
- Never silently suppress a failure

## Shell Scripts

- Open every shell script with `set -euo pipefail`
- No `|| true` or `2>/dev/null` standing in for a handler; check the exit code explicitly

## Messages and Logging

- Error messages say what to do, not just what went wrong
- Log enough context to diagnose without reproducing: inputs, relevant state, error details
- Never log secrets, tokens, passwords or credentials, not even at DEBUG
