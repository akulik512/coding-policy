#!/usr/bin/env bash
# Create the task worktree for one GitHub issue and install the project's
# agent rules in it.
#
# Usage: prepare-worktree.sh ISSUE BRANCH
#   ISSUE   the issue number
#   BRANCH  the new task branch, such as fix/42-csv-timeout
# Run it from the main checkout of the repository.
#
# Output (stdout): {"worktree", "branch", "base", "base_sha"}, where base is
#   origin's default branch the worktree starts from.
# Diagnostics (stderr): what failed and how to fix it.
# Exit: 0 worktree ready; 1 a git, fetch or rule install step failed, or the
#   worktree path or branch is taken by other work; 2 bad arguments.
# Side effects: fetches origin; adds the worktree under ~/.worktrees and its
#   branch; adds /.round/ once to the repository's shared info/exclude;
#   creates .round/ in the worktree; runs `acr install` there when the project
#   has agents.yaml. A rerun with the same arguments reuses the worktree.

set -euo pipefail

[ $# -eq 2 ] || { sed -n '2,10p' "$0" >&2; exit 2; }
issue=$1 branch=$2
case $issue in '' | *[!0-9]*) echo "ISSUE must be a number: $issue" >&2; exit 2 ;; esac
git check-ref-format --branch "$branch" >/dev/null 2>&1 || { echo "not a valid branch name: $branch" >&2; exit 2; }

json_string() { # escape backslashes and double quotes for a JSON string
  local s=${1//\\/\\\\}
  printf '"%s"' "${s//\"/\\\"}"
}

root="$(git rev-parse --show-toplevel)"
git fetch -q origin || { echo "git fetch origin failed" >&2; exit 1; }
head_ref="$(git symbolic-ref -q --short refs/remotes/origin/HEAD)" || {
  echo "origin has no default branch here; run: git remote set-head origin --auto" >&2
  exit 1
}
base=${head_ref#origin/}
path="$HOME/.worktrees/$(basename "$root")-$issue"

if [ -e "$path" ]; then
  ours="$(cd "$(git rev-parse --git-common-dir)" && pwd -P)"
  theirs="$(cd "$path" && cd "$(git rev-parse --git-common-dir 2>/dev/null || echo /nonexistent)" 2>/dev/null && pwd -P || true)"
  if [ "$theirs" != "$ours" ]; then
    echo "$path belongs to another repository; finish or remove that work first" >&2
    exit 1
  fi
  current="$(git -C "$path" branch --show-current 2>/dev/null || true)"
  if [ "$current" != "$branch" ]; then
    echo "$path exists and is not on $branch; finish or remove that work first" >&2
    exit 1
  fi
else
  if git show-ref -q --verify "refs/heads/$branch"; then
    echo "branch $branch already exists; pick another name or finish that work" >&2
    exit 1
  fi
  mkdir -p "$HOME/.worktrees"
  git worktree add -q -b "$branch" "$path" "origin/$base"
fi

exclude="$(git rev-parse --git-common-dir)/info/exclude"
mkdir -p "$(dirname "$exclude")"
grep -qx '/.round/' "$exclude" 2>/dev/null || echo '/.round/' >>"$exclude"
mkdir -p "$path/.round"

if [ -f "$path/agents.yaml" ]; then
  (cd "$path" && acr install --non-interactive >&2) || {
    echo "acr install failed in $path" >&2
    exit 1
  }
fi
if [ -n "$(git -C "$path" status --porcelain)" ]; then
  echo "$path is not clean after setup:" >&2
  git -C "$path" status --short >&2
  exit 1
fi

printf '{"worktree": %s, "branch": %s, "base": %s, "base_sha": "%s"}\n' \
  "$(json_string "$path")" "$(json_string "$branch")" "$(json_string "$base")" \
  "$(git rev-parse "origin/$base")"
