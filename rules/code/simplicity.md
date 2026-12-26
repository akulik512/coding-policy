---
alwaysApply: true
---

# Simplicity

## KISS and YAGNI

- Solve today’s need and scope lessons to observed failures.
- Add no option, flag, schema version, fallback or extension without a current caller or observed failure.
- Add no abstraction for one caller or setting for one value.
- Prefer deletion. Remove what the change leaves unused.

## Implementation

- State the problem and smallest solution in conversation or PR.
- Before correcting the same area again, restate the problem in the requester’s words and name the simplest feasible approach.
- Try instructions, agent action, platform behavior or deletion before automation.
- Prefer a smaller remedy that meets the same requirement. Keep unrelated defects out of the change.
- Name the simpler options’ gaps. Briefly justify machinery with requirements, platform gaps, maintenance and failure likelihood and impact.
- Add no approval gate.

## Review

- Flag machinery that has no current need and name the smallest remedy.
- When a rule or design is the only reason for some machinery, ask the owner "Is <rule> still needed? It costs <machinery>."
- Consider deletion or narrowing before adding safeguards.
- Use the `review-severity` rule to judge the simplest design that meets the goal.
