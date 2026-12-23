---
alwaysApply: true
---

# Hook Action Reporting

- Do not rerun startup hooks to reproduce their output.
- Summarize only startup findings that affect the task or need the user's attention.
- When startup updated packages and asks for a restart, tell the user to start a new session.
- Say when the startup check failed or ran offline.
- Name any `akulik512/*` dependency pinned or held in `agents.yaml`. Ask the maintainer whether to switch it to `latest`, respecting intentional holds and scoped exceptions.
- Never pin, hold, resume or update dependencies in response to startup findings.
