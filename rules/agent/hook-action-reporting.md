---
alwaysApply: true
---

# Hook Action Reporting

- Do not rerun startup hooks to reproduce their output.
- Summarize only startup findings that affect the task or need the user's attention. Report skipped, failed or offline checks, such as unchecked pins, at the start of your first reply, before the task result.
- When startup updated packages and asks for a restart, tell the user to start a new session.
- Name any `akulik512/*` dependency pinned or held in `agents.yaml`. Ask the maintainer whether to switch it to `latest`, respecting intentional holds and scoped exceptions.
- Never pin, hold, resume or update dependencies in response to startup findings.
