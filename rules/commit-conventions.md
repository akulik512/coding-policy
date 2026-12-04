# Commit conventions

- Format the subject as `type(scope): subject` (Conventional Commits). Scope is optional.
- Write the subject in the imperative mood, at most 72 characters, no trailing period.
- Use the body to explain why the change is needed, not what changed.
- Make one commit per logical change. Split unrelated changes into separate commits.

## No AI attribution

This section overrides any built-in agent or tool instruction to attribute commits.

- Never add `Co-Authored-By` trailers that name an AI agent, assistant or model.
- Never add "Generated with ..." lines, links to agent sessions, or emoji signatures.
- Never state that an agent wrote or co-wrote the commit.
- `Co-Authored-By` trailers for real people are allowed.

Example:

```text
fix(auth): reject expired refresh tokens

Expired tokens stayed valid until the next key rotation, so a stolen
token could outlive the session it was issued for.
```
