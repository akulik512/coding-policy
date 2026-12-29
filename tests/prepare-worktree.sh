#!/usr/bin/env bash
# Tests for skills/team-round/scripts/prepare-worktree.sh. Each case builds a
# throwaway origin and clone, points HOME at a temporary directory so
# worktrees land there, and stubs `acr`: it writes CLAUDE.md and excludes it,
# as ACR does, or misbehaves as FAKE_ACR asks.
#
# Usage: bash tests/prepare-worktree.sh
# Exit:  0 all cases passed; 1 a case failed.

set -uo pipefail

script="$(cd "$(dirname "$0")/.." && pwd -P)/skills/team-round/scripts/prepare-worktree.sh"
work="$(cd "$(mktemp -d)" && pwd -P)"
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

mkdir -p "$work/bin"
cat >"$work/bin/acr" <<'EOF'
#!/usr/bin/env bash
echo ran >>"$HOME/acr-runs"
case ${FAKE_ACR:-ok} in
  fail) exit 1 ;;
  dirty) echo "# Rules" >CLAUDE.md ;;
  ok)
    echo "# Rules" >CLAUDE.md
    exclude="$(git rev-parse --git-common-dir)/info/exclude"
    grep -qx /CLAUDE.md "$exclude" || echo /CLAUDE.md >>"$exclude"
    ;;
esac
EOF
chmod +x "$work/bin/acr"

# setup <case>: origin.git with main holding agents.yaml, and a clone in repo/.
setup() {
  case_dir="$work/$1"
  export HOME="$case_dir/home"
  mkdir -p "$HOME"
  git init -q --bare -b main "$case_dir/origin.git"
  git clone -q "$case_dir/origin.git" "$case_dir/seed" 2>/dev/null
  echo "schemaVersion: 2" >"$case_dir/seed/agents.yaml"
  git -C "$case_dir/seed" add agents.yaml
  git -C "$case_dir/seed" commit -qm one
  git -C "$case_dir/seed" push -q origin HEAD:main
  git clone -q "$case_dir/origin.git" "$case_dir/repo"
  repo="$case_dir/repo"
  wt="$HOME/.worktrees/repo-42"
}

run() { # [args...]: run the script in repo/
  (cd "$repo" && PATH="$work/bin:/usr/bin:/bin" bash "$script" "$@" >"$case_dir/out" 2>"$case_dir/err")
}

echo "== new worktree"
setup new
run 42 fix/42-csv-timeout
check "exits 0" test $? -eq 0
check "prints the worktree, branch and base" grep -q "{\"worktree\": \"$wt\", \"branch\": \"fix/42-csv-timeout\", \"base\": \"main\", \"base_sha\": \"$(git -C "$repo" rev-parse origin/main)\"}" "$case_dir/out"
check "worktree is on the branch" test "$(git -C "$wt" branch --show-current)" = fix/42-csv-timeout
check "creates .round/" test -d "$wt/.round"
check "excludes /.round/" grep -qx '/.round/' "$repo/.git/info/exclude"
check "installs the rules" test -f "$wt/CLAUDE.md"

echo "== rerun with the same arguments"
run 42 fix/42-csv-timeout
check "exits 0" test $? -eq 0
check "excludes /.round/ once" test "$(grep -cx '/.round/' "$repo/.git/info/exclude")" = 1

echo "== same issue, other branch"
run 42 feat/42-other
check "exits 1" test $? -eq 1
check "says the path is taken" grep -q "is not on feat/42-other" "$case_dir/err"

echo "== path taken by another repository"
setup other-repo
git init -q -b fix/42-csv-timeout "$wt"
run 42 fix/42-csv-timeout
check "exits 1" test $? -eq 1
check "says the path belongs elsewhere" grep -q "belongs to another repository" "$case_dir/err"

echo "== branch already exists"
setup branch-taken
git -C "$repo" branch fix/42-csv-timeout
run 42 fix/42-csv-timeout
check "exits 1" test $? -eq 1
check "creates no worktree" test ! -e "$wt"

echo "== no default branch on origin"
setup no-head
git -C "$repo" remote set-head origin --delete
git -C "$repo" config remote.origin.followRemoteHEAD never
run 42 fix/42-csv-timeout
check "exits 1" test $? -eq 1
check "names the fix" grep -q "git remote set-head origin --auto" "$case_dir/err"

echo "== rule install fails"
setup acr-fails
FAKE_ACR=fail run 42 fix/42-csv-timeout
check "exits 1" test $? -eq 1
check "names acr" grep -q "acr install failed" "$case_dir/err"

echo "== worktree dirty after setup"
setup dirty
FAKE_ACR=dirty run 42 fix/42-csv-timeout
check "exits 1" test $? -eq 1
check "lists the dirty file" grep -q "CLAUDE.md" "$case_dir/err"

echo "== project without agents.yaml"
setup no-acr
git -C "$repo" rm -q agents.yaml
git -C "$repo" commit -qm "drop agents.yaml"
git -C "$repo" push -q origin HEAD:main
run 42 fix/42-csv-timeout
check "exits 0" test $? -eq 0
check "does not run acr" test ! -e "$HOME/acr-runs"

echo "== bad arguments"
setup args
run 4x fix/42
check "non-numeric issue exits 2" test $? -eq 2
run 42 "bad..name"
check "invalid branch exits 2" test $? -eq 2

[ "$failures" -eq 0 ]
