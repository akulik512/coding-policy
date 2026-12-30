# Changelog

All notable changes to this package are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the package uses [Semantic Versioning](https://semver.org/).

## [1.1.1] - 2026-12-30

### Changed

- The local reviewer sees the task. `rex-review.sh` takes an optional
  `--task FILE` and puts its text in the reviewer's brief; the `release`
  skill passes the task when the change implements one, and `team-round`
  always passes the issue. The reviewer prompt takes the task's acceptance
  criteria as the scope of the review: a defect in code the change carries
  over unchanged, outside what the task asks to change, is advisory. Before,
  the reviewer learned the scope only from the dispositions of later rounds.

## [1.1.0] - 2026-12-29

First minor release after 1.0.1. It contains the unreleased 1.0.2, 1.0.3 and
1.0.4.

### Added

- The `team-round` skill takes one GitHub issue through a round in Rex. The
  lead checks that the issue has numbered acceptance criteria that do not
  contradict each other, prepares a task worktree with
  `scripts/prepare-worktree.sh`, writes a brief from `references/brief-dev.md`
  and runs a one-shot Claude Code developer in its own Rex window with
  `scripts/run-dev.sh`. It checks the candidate itself, then hands it to the
  `release` skill: the developer fixes blocking findings, at most two fix
  rounds, and merge waits for the user's explicit yes.
- `tests/prepare-worktree.sh` and `tests/run-dev.sh` test the scripts with
  stubs. The `round-no-criteria` and `round-contradiction` evals check that
  the round stops before any worktree on a bad issue.
- `scripts/run-evals.sh` puts a scenario's `bin/` first on the agent's
  `PATH`, for stub commands such as `gh`.
- `team-round` looks back at the review before merge (Step 8). It compares
  this PR's review findings with those of the last merged PRs and, for each
  finding that repeats, drafts a proposal: a recorded decision for a blocker
  declined again with the same evidence, or a rule for a real defect found
  again. Step 9 asks for a separate yes on each proposal next to the merge
  question; an approved project proposal becomes an issue for a normal round.
  The lead never writes a proposal itself. The `round-retro` eval covers it.

### Changed

- The `release` skill's local review runs as a one-shot Codex reviewer in its
  own Rex window when the agent is inside Rex, `codex` is installed and the
  agent is not Codex itself. The new `scripts/rex-review.sh` builds the brief
  from `references/reviewer.md`, runs `codex exec` in Codex's read-only
  sandbox, waits with Rex and prints a JSON verdict that
  `scripts/verdict.schema.json` describes. Without Rex or `codex`, the
  review runs in a subagent as before.
- `tests/rex-review.sh` tests the script with stub `rex` and `codex`; the
  `rex-review` eval runs the step with a live agent in Rex.

## [1.0.1] - 2026-12-29

### Fixed

- The `agent-worktree-isolation` contract lets cleanup delete a squash- or
  rebase-merged branch with `git branch -D` once its content is in the base
  branch or its pull request is merged at the branch tip. `git branch -d`
  always refuses such a branch, so cleanup after every squash merge stopped
  with the branch left behind. The new `squash-merged-cleanup` eval covers it.

## [1.0.0] - 2026-12-29

First stable release. The rules, skills and hooks are the same as in 0.1.31;
from here on, patch releases follow 1.0.0.

## [0.1.31] - 2026-12-27

### Changed

- Rules keep a short boundary of imperatives and route detail to contracts.
  `commit-conventions`, `simplicity`, `external-repo-contributions`,
  `no-secrets` and `file-hygiene` get new contracts with their previous full
  text. `testing-standards`, `dependency-management`, `language-diagnostics`,
  `ci-safety` and `verify-before-done` read their contract in full instead of
  listing sections. `response-clarity`, `code-formatting` and
  `reviewer-feedback-reading` drop their subsections. The realized `AGENTS.md`
  shrinks from 22 299 to about 17 400 bytes.
- The `coding-contracts` skill no longer lists contracts; the path pattern
  covers all of them.

## [0.1.30] - 2026-12-26

### Changed

- Rules `verify-before-done` and `review-severity` keep a short boundary and
  route to new contracts in `skills/coding-contracts/references/`, which hold
  their previous full text. The rules realized into `AGENTS.md` now fit the
  24 000-byte limit of Antigravity, which blocked publishing 0.1.29.
  `scripts/check-realization.sh` catches such a failure before a tag.

## [0.1.29] - 2026-12-26

### Changed

- Rule `documentation`: comments explain constraints, intent and
  non-obvious behavior next to the code, and such comments stay when the
  code around them changes.

## [0.1.28] - 2026-12-26

### Added

- Rule `rules/code/architecture-decisions.md` and its contract: a decision
  later work must honor (dependency, contract, storage, boundary, topology,
  security model) gets a numbered ADR in `docs/adr/` in the same PR, with
  Status, Date, Context, Decision and Consequences; an accepted ADR is
  superseded, never rewritten. Bug fixes, contract-preserving refactors and
  features inside the existing design get none.

## [0.1.27] - 2026-12-26

### Added

- Rule `rules/code/cross-boundary-changes.md` and its contract: before
  changing a shared contract, state the producer, writers, consumers,
  contract and verification command of each boundary; resolve compatibility
  explicitly; ship the change with its migration, consumers and tests; build
  a multi-component task one component at a time; report boundaries whose
  verification did not run.

## [0.1.26] - 2026-12-26

### Added

- Rule `rules/agent/environment-changes.md` and its contract: never edit
  dotfiles or change global tool versions, state the exact command and get a
  yes before a machine-level install, report a missing tool with its install
  command, and state the package, version and rejected standard-library
  alternative before adding, removing or upgrading a dependency. Installs in
  a CI job have a narrow carve-out.

## [0.1.25] - 2026-12-26

### Added

- Hook `hooks/git-sync.sh` (session start): fetch `origin` with a deadline
  and without repository hooks, fast-forward the default branch when it is
  checked out, clean and strictly behind, and report every other state
  (ahead, diverged, dirty, another branch, failed fetch) as session-start
  status.

### Changed

- Rules `sync-before-work` and `agent-worktree-isolation`: the hook's status
  counts as the session-start fetch and fast-forward; the agent does them
  itself only when the status is missing or reports a failed fetch.

## [0.1.24] - 2026-12-26

### Changed

- Rule `file-hygiene`: a request to commit reproducible output gets a
  warning that the rule forbids it and a confirmation question; the agent
  commits it only after an explicit yes.

## [0.1.23] - 2026-12-26

### Added

- Rule `rules/code/documentation.md`: update docs and comments a change
  makes stale in the same PR, keep docs concise, keep comments to a line or
  two without narration; stale or wrong docs block review, wording is
  advisory.

### Changed

- Contract `testing-standards` adds `Merit` (each test guards a plausible
  bug no other test catches), `Vacuous Tests` (a test that passes whether
  or not the behavior works is a defect), `Mutation Proof` (coverage and
  deletion claims are proven by mutation) and `Cost` (smallest fixtures, no
  production code only tests use). The rule's Required Read routes test
  authoring, deletion and review to them.
- Contract `ci-safety` and skill `release` Step 4 watch runs and checks
  with `--interval 30`; the `gh run watch` default of 3 seconds exhausts
  the GitHub API quota.
- Contract `context-writing-style` adds `Review`: style findings are
  advisory under `review-severity`; lost binding content or a broken
  exception blocks.
- Rule `simplicity`: when only a rule or design needs some machinery, ask
  the owner whether that rule is still needed and what it costs; shorter
  wording in Implementation.
- Rule `hook-action-reporting`: report skipped, failed or offline startup checks in
  the first reply, before task work.
- Contract `agent-worktree-isolation` adds `Main Checkout`: the session
  working in the main checkout fast-forwards it at start and after its own
  merges when it is clean, and reports instead of resetting, stashing or
  switching any other state. The rule itself names the `git merge
  --ff-only` step at session start.
- Rules `commit-conventions` and `sync-before-work` use shorter wording.
  Rules `no-secrets` and `file-hygiene` drop their section headings and
  read as one list. No obligation changes.

## [0.1.22] - 2026-12-25

### Added

- Rule `rules/git/agent-worktree-isolation.md` with its contract in
  `coding-contracts`: writes that may run alongside another agent go in a
  separate git worktree on a task branch, inspection of the shared checkout
  stays read-only, and the agent removes only its own worktree after the
  merge in a fixed order, leaving a locked worktree to its lock holder.

### Changed

- Skill `release` Step 6 removes the task's worktree under the new rule
  before deleting the merged branch.

## [0.1.21] - 2026-12-25

### Added

- Rule `rules/agent/script-delegation.md` with its contract in
  `coding-contracts`: reusable deterministic logic goes in executable
  scripts, reasoning stays with the model, no regex for meaning, scripts
  are real files with JSON output for machines and one purpose each.
  Scoped by `paths` to skills and scripts.
- Rule `rules/agent/script-as-black-box.md` with its contract in
  `coding-contracts`: a skill describes a script's inputs, outputs, exit
  codes and side effects and leaves thresholds, conditions and lists in
  the script. Scoped by `paths` to skill files.

### Changed

- Contract `skill-authoring` Scripts section points to the two new rules.

## [0.1.20] - 2026-12-25

### Added

- Rule `rules/agent/context-writing-style.md` with its contract in
  `coding-contracts`: text the agent loads without asking stays compact,
  explanations and incidents move to the PR description, constraints and
  literals stay, one directive per bullet, about 40 lines per rule. The
  rule is scoped by `paths` to rules, `SKILL.md`, `AGENTS.md` and
  `CLAUDE.md`.

## [0.1.19] - 2026-12-24

### Added

- Rule `rules/agent/skill-authoring.md` with its contract in
  `coding-contracts`: `SKILL.md` frontmatter, a name that no built-in
  command or other skill uses, an execution-mode preamble, flat numbered
  one-action steps, explicit handovers, compact `SKILL.md` with references
  beside it, calls to other skills by name, scripts for deterministic
  operations, and the ACR manifest entry. The rule is scoped by `paths` to
  skill files and `agent-plugin.yaml`.

### Changed

- Skill `release` follows `skill-authoring`: Step 6 "Merge and Release" is
  split into Step 6 "Merge the Pull Request" and Step 7 "Publish the
  Release", and every step states its handover explicitly. The
  `ci-safety` contract points to Step 7 for confirming a publication.

## [0.1.18] - 2026-12-24

### Added

- Rule `rules/git/reviewer-feedback-reading.md`: before disposing of
  feedback or merging, read every review body and inline comment in full
  across all authors, states and pages; treat states, counts and
  non-blocking labels as signals, not the text; a fresh approval does not
  prove earlier feedback was handled; summarize findings that affect the
  merge decision.

### Changed

- Rule `review-severity` and skill `release` Step 4 read feedback under
  `reviewer-feedback-reading`.

## [0.1.17] - 2026-12-24

### Added

- Rule `rules/git/review-severity.md`: label each review finding
  `[defect]`, `[policy mismatch]` or `[optional hardening]` with evidence,
  block only substantiated material defects and binding obligations, limit
  re-reviews to unresolved blockers and changed lines, and read every
  finding in full before acting. Advisories never require another push,
  review round or delivery step.

### Changed

- Skill `release`: the reviewer prompt and Step 2 grade and handle findings
  under `review-severity` instead of repeating its terms. Step 4 reads PR
  reviews and comments across all pages with `gh api --paginate`.
- Rules `boy-scout` and `simplicity` point to `review-severity` for
  advisories and for judging the simplest design.

## [0.1.16] - 2026-12-24

### Changed

- Rule `ci-safety` and its contract: watch a PR from push to merge through
  the `release` skill instead of a hand-rolled poll loop, leave the
  pre-merge watch to the step that merges, and confirm each publication as
  the skill's Step 6 requires.

## [0.1.15] - 2026-12-24

### Added

- Skill `skills/release`: takes finished work from a feature branch to a merged
  and released PR on GitHub. It runs readiness checks, gets an independent
  review from a separate reviewer agent (prompt in `references/reviewer.md`),
  opens the PR, watches CI and reviews, fixes blocking feedback, and stops for
  the user's explicit approval before it merges and releases through the
  project's own release path.

## [0.1.14] - 2026-12-24

### Added

- Rule `rules/git/ci-safety.md`: `<type>/<description>` branch names, no
  CI-skip markers, PRs for protected branches, CI changes only within the
  PR's stated scope, never disable or skip failing tests, never bypass a
  review gate, and watch every push to its required gates. Its contract
  `references/git/ci-safety.md` adds installing test tools in CI instead of
  skipping, watching a reviewer by its posted verdict rather than the check's
  colour, and diagnosing checks that sit queued because of a merge conflict.

## [0.1.13] - 2026-12-23

### Added

- Rule `rules/code/language-diagnostics.md`: use the project's language
  server while working, fix each finding or suppress it inline with a stated
  cause, never silence a whole file, and gate CI at zero findings with the
  same engine in batch mode. Its contract
  `references/code/language-diagnostics.md` covers module resolution and
  adopting the gate on a tree that was never checked.

## [0.1.12] - 2026-12-23

### Added

- Rule `rules/code/dependency-management.md`: prefer the standard library,
  declare and pin every dependency, give each pin a renewal mechanism, never
  vendor. Its contract `references/code/dependency-management.md` holds the
  full sections and the carve-outs with their preconditions. Its
  runtime-managed carve-out covers a consumer's ACR `agents.yaml`, where
  `akulik512/*` packages track `latest`.
- Rule `rules/agent/hook-action-reporting.md`: how to report what ACR's
  session-start freshness hook found; never pin, hold, resume or update
  dependencies in response.

### Changed

- The package moves from Tessl to ACR. The manifest is now
  `agent-plugin.yaml`; `.tessl-plugin/plugin.json` is removed. Install with
  `acr install akulik512/coding-policy`, validate with `acr validate .`,
  release with a `vX.Y.Z` tag and `acr publish`.
- The Tessl session-start hooks (`check-tessl-latest`) and their tests are
  removed. ACR installs its own session-start freshness hook in the project,
  which updates packages that track the latest release.
- Rules name other rules by ID (`commit-conventions`, `testing-standards`,
  `required-read`) instead of a `rules/...` path: ACR merges rules into the
  agent's instruction file, so those paths do not exist in a project.

## [0.1.11] - 2026-12-19

### Added

- Rule `rules/code/file-hygiene.md`: `.gitignore`, no reproducible output
  in git, lock files committed, results on stdout and diagnostics on
  stderr, exit codes, and safe reruns.

## [0.1.10] - 2026-12-19

### Changed

- `skills/coding-contracts/SKILL.md`, following the registry quality review:
  - the description triggers on a checkable condition, a rule naming a
    contract, and covers more ways users ask for tests, error handling and
    logging;
  - the body lists the shipped contracts and notes that
    `rules/agent/required-read.md` ships in this plugin.

## [0.1.9] - 2026-12-19

### Added

- Rule `rules/git/sync-before-work.md`: fetch before starting repository
  work, start from the fetched remote default or the ref the task names,
  and do not call a ref current without a verified fetch.
- Rule `rules/agent/external-repo-contributions.md`: in repositories the
  operator does not own, file nothing, comment on nothing and react to
  nothing without explicit permission naming the repository and action.

## [0.1.8] - 2026-12-19

### Added

- Rule `rules/agent/response-clarity.md`: lead replies with the answer,
  state the outcome and how it was verified, report errors plainly, and
  confirm destructive or irreversible actions first.

## [0.1.7] - 2026-12-19

### Added

- Rule `rules/code/no-secrets.md`: never commit or log secrets, read them
  from the environment, document variables in `.env.example`, scan for
  secrets before commit.
- Rule `rules/code/code-formatting.md`: let the project's formatter and
  linter decide style, run format and lint checks before tests, keep
  formatting in its own commit.

### Changed

- Rules are grouped into category folders: `rules/code/`, `rules/git/` and
  `rules/agent/`. Rule content and loading are unchanged; cross-references
  between rules point to the new paths.
- References follow the same layout: they move to
  `skills/coding-contracts/references/code/`, and the Required Read paths in
  `testing-standards` and `error-handling` point there.

## [0.1.6] - 2026-12-18

### Added

- Skill `skills/coding-contracts` with references for `testing-standards` and
  `error-handling`: the full contracts, including their narrow exceptions.
- Rule `rules/required-read.md`: a reference named in a rule's Required Read
  section binds as part of the rule.

### Changed

- `rules/testing-standards.md` and `rules/error-handling.md` are now short
  routers that name which reference sections to read for which task.
- `rules/boy-scout.md` rewritten: fix defects within the task; mention
  unrelated findings once instead of expanding the task.

### Removed

- `rules/commit-conventions.md`: the line contrasting PR focus with
  `boy-scout`, which no longer applies.

## [0.1.5] - 2026-12-07

### Added

- Rule `rules/simplicity.md`: KISS and YAGNI; add nothing without a current
  caller or an observed failure.
- Rule `rules/verify-before-done.md`: a task is done only with a shown passing
  run; report results faithfully.
- Rule `rules/testing-standards.md`: coverage, outcome-based assertions,
  determinism and test independence.
- Rule `rules/error-handling.md`: specific exceptions, no silent failures,
  actionable messages, no secrets in logs.

## [0.1.4] - 2026-12-04

### Changed

- `rules/commit-conventions.md`: commit subjects follow
  `<type>(<scope>): <imperative summary>`, the same format as PR titles.

## [0.1.3] - 2026-12-04

### Fixed

- `rules/boy-scout.md`: remove the reference to `rules/review-severity.md`,
  which this package does not contain.

## [0.1.2] - 2026-12-04

### Added

- Rule `rules/boy-scout.md`: fix problems you notice while working, or record
  them in a follow-up.

### Changed

- Rule `rules/commit-conventions.md` rewritten. It adds staging discipline and
  pull request rules.
  The `type(scope): subject` format is now required for PR titles only, not
  for commit subjects. Co-author trailers for real people are no longer
  mentioned explicitly.

## [0.1.1] - 2026-12-04

### Added

- Rule `rules/commit-conventions.md`: Conventional Commits format, one commit
  per logical change, and no AI attribution in commit messages.
- Patch-only versioning policy in `AGENTS.md`.

### Fixed

- `tessl plugin lint` passes now that the package declares a rule.

## [0.1.0] - 2026-12-04

### Added

- Package skeleton: `.tessl-plugin/plugin.json` manifest, empty `rules/`,
  `skills/` and `hooks/` directories, `README.md`, `AGENTS.md`.
- Scope boundary: the package holds only language- and stack-agnostic content.

### Known issues

- `tessl plugin lint` (CLI 0.127.0) rejects the package because it does not
  declare any rules, skills or hooks yet. This is expected for the skeleton
  and goes away with the first rule.
