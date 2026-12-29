#!/usr/bin/env bash
# Tests for skills/team-round/scripts/run-dev.sh. Each case builds a throwaway
# worktree with a brief and runs the script with stub `rex` and `claude` on
# PATH: the stub rex runs the command after `--`, or fails as FAKE_REX asks;
# the stub claude records its arguments and brief, then commits, leaves the
# tree dirty, skips the report or exits nonzero as FAKE_CLAUDE asks.
#
# Usage: bash tests/run-dev.sh
# Exit:  0 all cases passed; 1 a case failed.

set -uo pipefail

script="$(cd "$(dirname "$0")/.." && pwd -P)/skills/team-round/scripts/run-dev.sh"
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

mkdir -p "$work/bin" "$work/noclaude"
cat >"$work/bin/rex" <<'EOF'
#!/usr/bin/env bash
[ "${FAKE_REX:-ok}" = ok ] || exit 1
while [ $# -gt 0 ] && [ "$1" != "--" ]; do shift; done
shift
"$@"
EOF
cat >"$work/bin/claude" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$FAKE_LOG/args"
cat >"$FAKE_LOG/brief"
echo "worker output"
mode=${FAKE_CLAUDE:-ok}
[ "$mode" = fail ] && exit 5
echo change >>file.txt
[ "$mode" = dirty ] && exit 0
git commit -qam "feat: change"
[ "$mode" = no-report ] || echo "# Report" >.round/report-dev-1.md
EOF
ln -s "$work/bin/rex" "$work/noclaude/rex"
chmod +x "$work/bin/rex" "$work/bin/claude"

# setup <case>: a repository with one commit, .round/ excluded, and a brief.
setup() {
  wt="$work/$1"
  export FAKE_LOG="$work/$1.log"
  mkdir -p "$wt" "$FAKE_LOG"
  git init -q -b main "$wt"
  echo one >"$wt/file.txt"
  git -C "$wt" add file.txt
  git -C "$wt" commit -qm one
  echo /.round/ >>"$wt/.git/info/exclude"
  mkdir -p "$wt/.round"
  echo "Do the task." >"$wt/.round/brief-dev-1.md"
}

run() { # <PATH> [args...]: run the script with REX_BLOCK set
  local path=$1
  shift
  (cd "$work" && PATH="$path:/usr/bin:/bin" REX_BLOCK=block:test bash "$script" "$@" >"$FAKE_LOG/out" 2>"$FAKE_LOG/err")
}

echo "== worker commits and reports"
setup ok
run "$work/bin" "$wt" 1 'Bash(npm test:*)'
check "exits 0" test $? -eq 0
check "reports exit, head, one commit, clean tree and report" grep -q "{\"exit\": 0, \"head\": \"$(git -C "$wt" rev-parse HEAD)\", \"commits\": 1, \"clean\": true, \"report\": \"$wt/.round/report-dev-1.md\", \"log\": \"$wt/.round/dev-1.log\"}" "$FAKE_LOG/out"
check "worker got the brief" grep -q "Do the task." "$FAKE_LOG/brief"
check "worker output is in the log" grep -q "worker output" "$wt/.round/dev-1.log"
check "push is denied" grep -qx 'Bash(git push:\*)' "$FAKE_LOG/args"
check "gh is denied" grep -qx 'Bash(gh:\*)' "$FAKE_LOG/args"
check "the extra tool is allowed" grep -qx 'Bash(npm test:\*)' "$FAKE_LOG/args"
check "spending is capped" grep -qx -- '--max-budget-usd' "$FAKE_LOG/args"

echo "== worker fails"
setup fails
FAKE_CLAUDE=fail run "$work/bin" "$wt" 1
check "exits 0" test $? -eq 0
check "reports its exit status and no commits" grep -q '"exit": 5, .*"commits": 0, "clean": true, "report": null' "$FAKE_LOG/out"

echo "== worker leaves changes uncommitted"
setup dirty
FAKE_CLAUDE=dirty run "$work/bin" "$wt" 1
check "reports a dirty tree" grep -q '"commits": 0, "clean": false' "$FAKE_LOG/out"

echo "== worker writes no report"
setup no-report
FAKE_CLAUDE=no-report run "$work/bin" "$wt" 1
check "reports a null report" grep -q '"commits": 1, "clean": true, "report": null' "$FAKE_LOG/out"

echo "== worktree path with a quote"
setup "it's here"
run "$work/bin" "$wt" 1
check "exits 0" test $? -eq 0
check "escapes nothing it does not need to" grep -q "\"log\": \"$wt/.round/dev-1.log\"" "$FAKE_LOG/out"

echo "== Rex cannot start the worker"
setup no-start
FAKE_REX=fail run "$work/bin" "$wt" 1
check "exits 1" test $? -eq 1

echo "== not inside Rex"
setup no-rex
(cd "$work" && PATH="$work/bin:/usr/bin:/bin" REX_BLOCK= bash "$script" "$wt" 1 >"$FAKE_LOG/out" 2>/dev/null)
check "exits 3" test $? -eq 3
check "says why" grep -q '"unavailable": "not running inside Rex"' "$FAKE_LOG/out"

echo "== claude not installed"
setup no-claude
run "$work/noclaude" "$wt" 1
check "exits 3" test $? -eq 3
check "says why" grep -q '"unavailable": "claude is not installed"' "$FAKE_LOG/out"

echo "== bad arguments"
setup args
run "$work/bin" "$wt" 2
check "missing brief exits 2" test $? -eq 2
run "$work/bin" "$wt" x
check "non-numeric round exits 2" test $? -eq 2

[ "$failures" -eq 0 ]
