---
alwaysApply: true
description: Start repository work from a freshly fetched remote default or the ref the task names
---

# Sync Before Work

- Run `git fetch origin` before starting repository work, unless this session already fetched the same repository successfully. A `Session-start status — git sync:` line without a failed fetch counts as that fetch.
- If fetch success is unverified, say so and do not call the ref current.
- Start new work from the fetched remote default. Fast-forward an idle local default when safe. If it diverged, preserve its local commits and use the remote default for new work.
- When the task names a specific ref, review or edit that ref instead. Report the named ref you reviewed.
- Recheck conclusions drawn from stale source.
