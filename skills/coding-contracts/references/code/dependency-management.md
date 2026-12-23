# Dependency Management

## Stdlib First

- Prefer the standard library over external dependencies
- Only add a dependency when it provides significant value over a stdlib solution

## Declaration

- All dependencies declared in the project's manifest file (e.g., `pyproject.toml`, `package.json`, `go.mod`, `Cargo.toml`)
- No undeclared dependencies — if your code imports it, the manifest lists it

## Pinning

- Pin versions or use a lock file to ensure reproducible builds
- Lock files are committed to the repo
- A lock file here pins dependencies that this repo's build, test, or CI resolves
- A tool's record of what it installed on one machine is per-machine installer state, not a lock file (e.g., `skills-lock.json` from the `skills` installer, listing skills installed into this machine's agent directories)
- Per-machine installer state may be gitignored
- A file that records resolved dependencies and that a build, test, or CI step in this repo reads is a lock file, whatever it is called

## Freshness

- Every pinned dependency needs a stated renewal mechanism
- Automate it where a scanner supports the ecosystem: a committed Dependabot or Renovate config
- Where no scanner tracks the pin — a version baked into a script or action step, a pinned model version behind a bounded classification — document the renewal cadence beside the pin
- A version bump is its own focused change, never bundled with feature work
- Formatter and linter bumps especially (see the `commit-conventions` rule, One Change Per Commit)
- Match a stale pin locally to ship the current task; bump it in a separate change

## Runtime-Managed Manifest Carve-Out

- Narrow exception for runtime-managed manifests
- Applies when a tool produces the resolved-version state at runtime and gitignores it, in either shape:
  - the tool rewrites the manifest in place
  - the manifest holds a stable floating specifier and the tool resolves it into a separate gitignored resolved state
- The manifest may use a floating-but-explicit specifier (e.g., `requested: latest`) and skip the lock file
- Preconditions (each covered manifest, all required):
  1. Project policy or dependency documentation names the carve-out and every covered manifest
- Every other manifest in the repo still pins

### Authority of Record — consumer `agents.yaml`

- Covered manifest: a consumer project's ACR `agents.yaml`
- With `freshness: install`, ACR resolves it into `.agents/registry.lock`, which `.agents/.gitignore` keeps out of git
- `akulik512/*`-owned dependencies are installed without a version (`acr install akulik512/<package>`), which records `requested: latest`
- Deterministic check: ACR's session-start freshness hook, which `acr install` adds under `freshness: install`; it updates `latest` dependencies at most once a day and never advances a pin
- The consumer project keeps `freshness: install` and commits `agents.yaml` and `.agents/.gitignore`
- Other ACR dependencies pin (`acr install owner/repo@vX.Y.Z`) and stay out of scope; a project that pins them uses `freshness: outdated` and commits the lock

## Adversarial-Freshness Dependency Carve-Out

- Narrow exception for a dependency whose value is tracking an adversary, not a version
- Applies when the upstream ships countermeasures against an actively-adapting opponent (browser-fingerprint evasion, malware signatures, threat feeds, blocklists) AND the consumed surface is data or rendered output, not a versioned API contract
- A pin degrades the capability rather than stabilizing it: the pin's renewal cadence competes with the adversary's release cadence, and staleness surfaces as silent capability loss, never as a build break
- The covered reference MAY use a floating specifier (e.g., a `:latest` container tag)
- The exemption reaches that reference alone — never the project's lock file, and never a sibling dependency in the same manifest
- Preconditions (each covered reference, all required):
  1. The project documents every covered reference, the adversary being tracked, and why a pin degrades rather than stabilizes
- "The upstream releases often" does NOT qualify. See Freshness
- "Pinning is inconvenient" does NOT qualify
- A dependency whose consumed surface is a versioned API does NOT qualify in an adversarial domain
- Every other dependency in the repo still pins with a stated renewal mechanism

## First-Party Co-Shipped Dependency Carve-Out

- Narrow exception for a dependency the same owner writes, reviews, and deploys in lock-step with its consumer
- Applies when the dependency has no release train of its own: the consumer rebuilds against the dependency's default branch on every deploy, and no third artifact selects a version between them
- The install reference resolves to the dependency's current default branch on every consumer deploy
- The exemption reaches that reference alone — never the project's lock file, and never a sibling dependency in the same manifest
- Preconditions (each covered reference, all required):
  1. Project documentation names every covered reference, who owns both sides, and what stands in for the version-bump review
  2. The dependency's default branch is CI-gated: CI runs its test suite on every merge to the default branch
  3. Consumer rebuilds refetch the reference on every deploy
- "We wrote it" alone does NOT qualify — a dependency with its own release train still pins
- "The bump PRs are noise" does NOT qualify. See Freshness
- A consumed surface the owner does not control end-to-end does NOT qualify
- Every other dependency in the repo still pins with a stated renewal mechanism

## OS-Package Runtime Carve-Out

- Narrow exception for a package installed from the base image's OS package manager inside a container image (`apt-get install`, `apk add`, `dnf install`)
- Applies when the distro archive serves only the current version of a package, so a literal version pin stops resolving at the next security update
- The consumed surface is a command-line invocation or a distro-managed ABI, not a semver-governed source API the project compiles or imports against
- The covered install MAY omit the version specifier
- The exemption reaches the named packages alone — never a language package manager in the same image (`pip`, `npm`, `gem`), which pins normally
- Preconditions (each covered image, all required):
  1. Project documentation names every covered image, the exact package set, and the rebuild cadence that stands in for a pin
  2. The image's base is pinned to a specific tag or digest and scanner-tracked
  3. The image is rebuilt on a stated recurring cadence
- "Pinning apt is annoying" does NOT qualify — the archive-retention failure mode is the test, and a distro that serves historical versions does not meet it
- A language-ecosystem dependency does NOT qualify, whatever installs it
- Every other dependency in the repo still pins with a stated renewal mechanism

## Same-Repo Reusable-Workflow Action Carve-Out

- Narrow exception for a reusable workflow (`on: workflow_call`) referencing a composite action in its OWN repository
- Applies when one repo hosts both the reusable workflow and the action it invokes, and external repos call that workflow — a `./` local path resolves against the caller's checkout (which lacks the action), forcing a full `owner/repo/.../action@ref` self-reference
- The self-reference MAY track the hosting repo's default branch (`@main`) instead of a pin
- Preconditions (all required):
  1. The referenced action lives in the same repository as the reusable workflow
  2. Workflow and action move together on the default branch
  3. The external caller's WORKFLOW ref follows Pinning above
- Every external action reference still pins with a scanner-tracked renewal per Freshness

## No Vendoring

- Don't copy library source code into the repo
- Use the language's package manager to install dependencies
- ACR packages count as dependencies — never vendor them. Install via `acr install`; don't commit what ACR realizes into the consumer repo (`acr__*` files under agent directories, `acr:begin` … `acr:end` blocks in instruction files)
- Governs this repository's own dependencies and the content this repository commits — never a product's documented runtime behavior toward a user's project
- Product code that copies third-party content into a user's project by documented design (e.g., a migration bridge, an offline mirror, a fallback the product installs and later removes) is out of scope
- Reviewing that copying is a correctness question under the other rules, not a No Vendoring violation

## Dependency Groups

- Separate test/dev dependencies from production dependencies
- Use the project's convention for grouping (e.g., `[test]` extras, `devDependencies`, build tags)

## CI Compatibility

- Every dependency must be installable in CI
- If something exists as a package, install it properly
