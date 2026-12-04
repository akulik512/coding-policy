# AGENTS.md

Instructions for AI agents working on **this repository**, the source of the
`akulik512/coding-policy` Tessl package. They govern how the package is
maintained; they are not part of what the package ships.

## Scope boundary

The package is language-agnostic. Add content only if it holds for any
language and any stack. If a rule mentions a specific language, framework,
build tool or project (Java, Spring, Gradle, a particular service, ...), it
does not belong here: it belongs in that project's own `AGENTS.md` or local
rules. When in doubt, leave it out and ask the owner.

## Layout

- `.tessl-plugin/plugin.json`: the manifest. Use only fields documented in the
  Tessl configuration reference (https://docs.tessl.io/reference/configuration).
  Do not invent fields.
- `rules/`: one Markdown file per rule, listed in the manifest's `rules`.
- `skills/<name>/SKILL.md`: one directory per skill, listed in `skills`.
- `hooks/`: hook scripts, wired through the manifest's `hooks` field.

## Working rules

- Add nothing "for the future". Every rule, skill, hook, script or CI step
  appears only when it is needed, together with the reason for it.
- Run `tessl plugin lint` after every change to the manifest or the content
  directories, and fix what it reports.
- Versioning: every change to the package increments only the last number
  of `version` in the manifest (0.1.1, 0.1.2, 0.1.3, ...). Never bump the
  minor or major number unless the owner says so explicitly. Add a matching
  entry to `CHANGELOG.md` in the same change.
- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`,
  `chore:`, ...).
- Changes reach `main` only through pull requests, merged with squash. The
  history of `main` is made of PR titles: each PR becomes one commit whose
  subject is the PR title, so the title must follow
  `<type>(<scope>): <imperative summary>`. Branch commits survive only in
  the body of that squash commit.
- Never publish to the Tessl registry, push, or create remotes unless the
  owner asks for it explicitly.
