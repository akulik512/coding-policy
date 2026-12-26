# Environment Changes

## Machine-Level Installs

- Never run a machine-level install without stating the exact command and getting a yes: a system package manager (`brew install`, `apt install`), a global or user install of a language package manager (`npm install -g`, `pip install --user`, `cargo install`, `gem install`), or an OS tool update (`xcode-select --install`, `softwareupdate`)
- Never edit shell rc files (`~/.zshrc`, `~/.bashrc`, `~/.profile`), `~/.gitconfig` or other dotfiles. The user's dotfiles are theirs
- Never change global tool versions (`nvm alias default`, `pyenv global`, `sdk default`, `xcode-select --switch`)
- Report a missing tool with the install command the user can run. Do not install it on their behalf
- Project-local, gitignored installs (`node_modules`, a `.venv`, wrapper downloads of a build tool) are part of the build and need no consent

## New Project Dependencies

- Adding a library, plugin or CI action to a manifest is a stated decision, never a side effect of making something work
- The statement names the package, the version and the standard-library alternative rejected, under Stdlib First of the `dependency-management` rule
- In an autonomous session, a one-line statement in the reply before the edit satisfies this
- A disputed choice, such as two candidate libraries or a heavy framework for a small need, gets one question. Then proceed with the answer
- Removing or upgrading a dependency uses the same statement

## CI Runner Carve-Out

- Narrow exception for installs inside a CI job
- Preconditions (all required):
  1. The install runs on the CI runner, never on the developer's machine
  2. The PR's title and body scope the work as a CI change, or the install is part of an existing job the PR already changes in scope
  3. The installed version is pinned with a renewal mechanism under Freshness of the `dependency-management` rule
- Every other install still follows Machine-Level Installs and New Project Dependencies
