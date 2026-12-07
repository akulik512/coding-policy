---
alwaysApply: true
---

# Testing Standards

## Coverage

- Test every shipped module; no untested code ships
- Follow the project's test file naming convention

## Assertions

- Assert outcomes, not implementation details
- If an internal refactor breaks a test, the test was testing the wrong thing

## Determinism

- Use fixed test data; never let runtime randomness shape the inputs
- Never depend on the real clock: inject or freeze "now"
- Flaky tests are bugs: find the root cause, never retry and hope

## Independence

- Each test runs on its own: no shared mutable state, and order must not matter
- Clean up after the test: temporary files, database state, mocks
