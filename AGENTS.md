# AGENTS.md

Instructions for AI agents working on **this repository**, the source of the
`akulik512/coding-policy` ACR package. They govern how the package is
maintained; they are not part of what the package ships.

## Scope boundary

The package is language-agnostic. Add content only if it holds for any
language and any stack. If a rule mentions a specific language, framework,
build tool or project (Java, Spring, Gradle, a particular service, ...), it
does not belong here: it belongs in that project's own `AGENTS.md` or local
rules. When in doubt, leave it out and ask the owner.

## Layout

- `agent-plugin.yaml`: the manifest. Use only fields documented in the ACR
  package manifest reference (https://context.supply/).
  Do not invent fields.
- `rules/<category>/`: one Markdown file per rule, listed in the manifest's
  `artifacts.rules`. Categories only group files for people; agents load rules the same
  way regardless of folder.
  - `code/`: how to write code (tests, errors, simplicity, cleanup).
  - `git/`: commits, branches and pull requests.
  - `agent/`: how the agent works and reports, and rules that make other
    rules binding.
  Add a category only when a rule does not fit an existing one. Rule file
  names stay unique across categories: the file name is the rule's ID.
  A rule names another rule by ID, not by path: ACR merges rules into the
  agent's instruction file, so `rules/...` paths do not exist in a project.
- `skills/coding-contracts/references/<category>/<rule>.md`: the full
  contract behind a rule's Required Read section. A reference sits in the
  same category folder and has the same file name as its rule.
- `skills/<name>/SKILL.md`: one directory per skill, listed in
  `artifacts.skills`. A script the skill runs, `skills/<name>/scripts/<script>.sh`,
  has its tests in `tests/<script>.sh`. Run them after changing the script.
- `hooks/<name>.sh`: one script per hook, listed in `artifacts.hooks`, with
  its tests in `tests/<name>.sh`. Run them after changing the hook.
- `evals/<scenario>/`: an eval scenario that checks a rule's effect on a
  live agent. `task.md` is the prompt, `check.sh` checks the outcome, and the
  optional `setup.sh`, `tools`, `env` and `bin/` prepare the repository, allow
  more tools, set environment variables and put stub commands first on
  `PATH`. `evals/fixture/` is the repository every scenario starts from;
  `evals/lib.sh` holds shared helpers. The package does not ship `evals/`.
- `scripts/run-evals.sh`: runs the scenarios. See the README.
- `scripts/check-realization.sh`: installs the checkout for every agent ACR
  realizes at publish time. Run it before pushing a release tag: `acr publish`
  refuses a package whose rules exceed an agent's instruction-file limit, such
  as Antigravity's 24 000 bytes for `AGENTS.md`.

## Working rules

- Add nothing "for the future". Every rule, skill, hook, script or CI step
  appears only when it is needed, together with the reason for it.
- Run `acr validate .` after every change to the manifest or the content
  directories, and fix what it reports.
- After changing a rule, run the eval scenarios that name it in their
  `check.sh`, and add or update a scenario when a change has none. A
  scenario must fail with `--no-agent`.
- Versioning: every change to the package increments only the last number
  of `version` in the manifest (1.0.1, 1.0.2, 1.0.3, ...). Never bump the
  minor or major number unless the owner says so explicitly. Add a matching
  entry to `CHANGELOG.md` in the same change.
- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`,
  `chore:`, ...).
- Never publish a release (`acr publish`), push, or create remotes unless the
  owner asks for it explicitly.
