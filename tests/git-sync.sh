#!/usr/bin/env bash
# Tests for hooks/git-sync.sh. Each case builds throwaway repositories in a
# temporary directory, runs the hook and checks its output and the refs.
#
# Usage: bash tests/git-sync.sh
# Exit:  0 all cases passed; 1 a case failed.

set -uo pipefail

hook="$(cd "$(dirname "$0")/.." && pwd -P)/hooks/git-sync.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failures=0

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

check() { # <description> <command...>
  local description=$1
  shift
  if "$@"; then
    echo "  ok    $description"
  else
    echo "  FAIL  $description"
    failures=$((failures + 1))
  fi
}

# setup <case>: origin.git with one commit on main, and a clone in repo/.
setup() {
  case_dir="$work/$1"
  mkdir -p "$case_dir"
  git init -q --bare -b main "$case_dir/origin.git"
  git clone -q "$case_dir/origin.git" "$case_dir/repo" 2>/dev/null
  git -C "$case_dir/repo" switch -q -c main
  echo one >"$case_dir/repo/file.txt"
  git -C "$case_dir/repo" add file.txt
  git -C "$case_dir/repo" commit -qm one
  git -C "$case_dir/repo" push -q -u origin main
  git -C "$case_dir/repo" remote set-head origin main
  repo="$case_dir/repo"
}

# upstream_commit <file> <content>: add a commit to origin's main from another clone.
upstream_commit() {
  local clone="$case_dir/upstream"
  [ -d "$clone" ] || git clone -q "$case_dir/origin.git" "$clone"
  git -C "$clone" pull -q
  echo "$2" >"$clone/$1"
  git -C "$clone" add "$1"
  git -C "$clone" commit -qm "upstream $1"
  git -C "$clone" push -q origin main
}

local_commit() {
  echo "$1" >>"$repo/local.txt"
  git -C "$repo" add local.txt
  git -C "$repo" commit -qm "local $1"
}

run_hook() { # [dir]; sets out
  out="$(cd "${1:-$repo}" && CLAUDE_PROJECT_DIR="${1:-$repo}" bash "$hook")"
}

says() { printf '%s' "$out" | grep -qF -- "$1"; }
silent() { [ -z "$out" ]; }
valid_json() {
  printf '%s' "$out" | python3 -c 'import json, sys
d = json.load(sys.stdin)["hookSpecificOutput"]
assert d["hookEventName"] == "SessionStart"
assert d["additionalContext"].startswith("Session-start status — git sync: ")'
}
main_at() { [ "$(git -C "$repo" rev-parse main)" = "$1" ]; }
main_matches_origin() { [ "$(git -C "$repo" rev-parse main)" = "$(git -C "$case_dir/origin.git" rev-parse main)" ]; }

echo "== outside a repository"
mkdir -p "$work/plain"
run_hook "$work/plain"
check "prints nothing" silent

echo "== no origin"
mkdir -p "$work/no-origin" && git -C "$work/no-origin" init -q
run_hook "$work/no-origin"
check "prints nothing" silent

echo "== in sync"
setup in-sync
run_hook
check "valid status JSON" valid_json
check "says in sync" says "in sync with \`origin/main\`"

echo "== behind, clean, on main"
setup behind-clean
upstream_commit file.txt two
run_hook
check "valid status JSON" valid_json
check "says fast-forwarded" says "fast-forwarded \`main\` by 1 commit(s)"
check "main moved to origin/main" main_matches_origin
check "work tree updated" grep -qx two "$repo/file.txt"

echo "== behind, uncommitted change"
setup behind-dirty
upstream_commit file.txt two
before="$(git -C "$repo" rev-parse main)"
echo draft >>"$repo/file.txt"
run_hook
check "says uncommitted changes" says "uncommitted changes"
check "main not moved" main_at "$before"
check "edit kept" grep -qx draft "$repo/file.txt"

echo "== behind, other branch checked out"
setup behind-branch
upstream_commit file.txt two
before="$(git -C "$repo" rev-parse main)"
git -C "$repo" switch -q -c feature
run_hook
check "names the checked-out branch" says "\`feature\` is checked out"
check "main not moved" main_at "$before"
check "still on feature" [ "$(git -C "$repo" branch --show-current)" = feature ]

echo "== behind, untracked file in the way"
setup behind-untracked
upstream_commit new.txt upstream
before="$(git -C "$repo" rev-parse main)"
echo mine >"$repo/new.txt"
run_hook
check "says the merge refused" says "refused"
check "main not moved" main_at "$before"
check "untracked file kept" grep -qx mine "$repo/new.txt"

echo "== behind, untracked file elsewhere"
setup behind-untracked-other
upstream_commit file.txt two
echo scratch >"$repo/scratch.txt"
run_hook
check "says fast-forwarded" says "fast-forwarded"
check "untracked file kept" grep -qx scratch "$repo/scratch.txt"

echo "== repository hooks do not run"
setup repo-hooks
upstream_commit file.txt two
printf '#!/bin/sh\ntouch "%s/hook-ran"\n' "$case_dir" >"$repo/.git/hooks/post-merge"
chmod +x "$repo/.git/hooks/post-merge"
run_hook
check "says fast-forwarded" says "fast-forwarded"
check "post-merge hook did not run" [ ! -e "$case_dir/hook-ran" ]

echo "== ahead"
setup ahead
local_commit a
run_hook
check "says ahead" says "1 commit(s) ahead"

echo "== diverged"
setup diverged
upstream_commit file.txt two
local_commit a
before="$(git -C "$repo" rev-parse main)"
run_hook
check "says diverged" says "diverged"
check "main not moved" main_at "$before"

echo "== fetch fails"
setup fetch-fails
git -C "$repo" remote set-url origin "$case_dir/missing.git"
run_hook
check "valid status JSON" valid_json
check "says fetch failed" says "fetch from origin failed"
check "says not verified" says "sync not verified"

echo "== fetch hangs"
setup fetch-hangs
git -C "$repo" config remote.origin.uploadpack "sleep 30; git-upload-pack"
start=$SECONDS
out="$(cd "$repo" && CLAUDE_PROJECT_DIR="$repo" GIT_SYNC_FETCH_TIMEOUT=1 bash "$hook")"
check "says the fetch was stopped" says "stopped after 1s"
check "returns within 5 seconds" [ $((SECONDS - start)) -lt 5 ]

echo
if [ "$failures" -eq 0 ]; then
  echo "all passed"
else
  echo "$failures failed"
  exit 1
fi
