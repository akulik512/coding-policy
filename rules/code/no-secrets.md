---
alwaysApply: true
---

# No Secrets

## Required Read

- Before handling credentials, `.env` files, CI secrets or secret scanning, read `skills/coding-contracts/references/code/no-secrets.md` in full.

## Boundary

- Never commit, hardcode or log a secret. Read it from an environment variable or a secrets manager.
- Rotate a committed secret. Removing the commit is not enough.
