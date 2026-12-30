#!/usr/bin/env bash
# Tests for skills/release/scripts/rex-review.sh. Each case builds a throwaway
# repository and runs the script with stub `rex` and `codex` commands on PATH:
# the stub rex runs the command after `--`, the stub codex records its
# arguments and brief and writes the verdict that FAKE_VERDICT_SHA names.
#
# Usage: bash tests/rex-review.sh
# Exit:  0 all cases passed; 1 a case failed.

set -uo pipefail

script="$(cd "$(dirname "$0")/.." && pwd -P)/skills/release/scripts/rex-review.sh"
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

mkdir -p "$work/bin" "$work/nocodex"
cat >"$work/bin/rex" <<'EOF'
#!/usr/bin/env bash
while [ $# -gt 0 ] && [ "$1" != "--" ]; do shift; done
shift
"$@"
EOF
cat >"$work/bin/codex" <<'EOF'
#!/usr/bin/env bash
echo "$*" >"$FAKE_LOG/args"
out=""
while [ $# -gt 0 ]; do
  [ "$1" = "-o" ] && out=$2
  shift
done
cat >"$FAKE_LOG/brief"
[ "${FAKE_EXIT:-0}" -eq 0 ] || exit "$FAKE_EXIT"
printf '{"sha":"%s","verdict":"%s","findings":[%s]}' "$FAKE_VERDICT_SHA" "${FAKE_VERDICT:-approve}" "${FAKE_FINDINGS:-}" >"$out"
EOF
ln -s "$work/bin/rex" "$work/nocodex/rex"
chmod +x "$work/bin/rex" "$work/bin/codex"

# setup <case>: a repository with a base commit and a head commit.
setup() {
  repo="$work/$1"
  export FAKE_LOG="$work/$1.log"
  mkdir -p "$repo" "$FAKE_LOG"
  git init -q -b main "$repo"
  echo one >"$repo/file.txt"
  echo "# Rules" >"$repo/CLAUDE.md"
  git -C "$repo" add file.txt
  git -C "$repo" commit -qm one
  echo two >>"$repo/file.txt"
  git -C "$repo" commit -qam two
  base="$(git -C "$repo" rev-parse HEAD~1)"
  head="$(git -C "$repo" rev-parse HEAD)"
  export FAKE_VERDICT_SHA=$head
}

run() { # <PATH> [args...]: run the script in $repo with REX_BLOCK set
  local path=$1
  shift
  (cd "$repo" && PATH="$path:/usr/bin:/bin" REX_BLOCK=block:test bash "$script" "$@" >"$FAKE_LOG/out" 2>"$FAKE_LOG/err")
}

echo "== verdict for the head commit"
setup ok
run "$work/bin" "$base" HEAD 1
check "exits 0" test $? -eq 0
check "prints the verdict for the head SHA" grep -q "\"sha\":\"$head\"" "$FAKE_LOG/out"
check "runs codex read-only and ephemeral" grep -q -- "--ephemeral --sandbox read-only" "$FAKE_LOG/args"
check "brief carries the reviewer prompt" grep -q "You are an independent code reviewer" "$FAKE_LOG/brief"
check "brief names base, head and round" grep -q "Base: $base. Head: $head. Round 1." "$FAKE_LOG/brief"
check "brief names the instruction file" grep -q '`CLAUDE.md`' "$FAKE_LOG/brief"

echo "== checkout path with a quote"
setup "it's here"
run "$work/bin" "$base" HEAD 1
check "exits 0" test $? -eq 0
check "codex gets the path intact" grep -q -- "-C $repo " "$FAKE_LOG/args"

echo "== not inside Rex"
setup no-rex
(cd "$repo" && PATH="$work/bin:/usr/bin:/bin" REX_BLOCK= bash "$script" "$base" HEAD 1 >"$FAKE_LOG/out" 2>/dev/null)
check "exits 3" test $? -eq 3
check "says why" grep -q '"unavailable": "not running inside Rex"' "$FAKE_LOG/out"

echo "== codex not installed"
setup no-codex
run "$work/nocodex" "$base" HEAD 1
check "exits 3" test $? -eq 3
check "says why" grep -q '"unavailable": "codex is not installed"' "$FAKE_LOG/out"

echo "== reviewer fails"
setup fails
FAKE_EXIT=7 run "$work/bin" "$base" HEAD 1
check "exits 1" test $? -eq 1
check "prints no verdict" test ! -s "$FAKE_LOG/out"

echo "== verdict for another commit"
setup other-sha
FAKE_VERDICT_SHA=$base run "$work/bin" "$base" HEAD 1
check "exits 1" test $? -eq 1
setup head-only-in-evidence
FAKE_VERDICT_SHA=$base FAKE_FINDINGS='{"tag":"optional hardening","blocking":false,"file":"file.txt","line":2,"finding":"f","evidence":"seen at '"$head"'","remedy":"r"}' \
  run "$work/bin" "$base" HEAD 1
check "head SHA only in the evidence exits 1" test $? -eq 1

echo "== verdict contradicts its findings"
blocker='{"tag":"defect","blocking":true,"file":"file.txt","line":2,"finding":"f","evidence":"e","remedy":"r"}'
setup approve-with-blocker
FAKE_FINDINGS=$blocker run "$work/bin" "$base" HEAD 1
check "approve with a blocking finding exits 1" test $? -eq 1
setup changes-without-blocker
FAKE_VERDICT=changes-requested run "$work/bin" "$base" HEAD 1
check "changes-requested without a blocking finding exits 1" test $? -eq 1
setup changes-with-blocker
FAKE_VERDICT=changes-requested FAKE_FINDINGS=$blocker run "$work/bin" "$base" HEAD 1
check "changes-requested with a blocking finding exits 0" test $? -eq 0

echo "== later round"
setup round2
run "$work/bin" "$base" HEAD 2
check "without PREVIOUS exits 2" test $? -eq 2
echo "1. [defect] file.txt:2: declined, evidence attached" >"$work/previous.md"
run "$work/bin" "$base" HEAD 2 "$work/previous.md"
check "with PREVIOUS exits 0" test $? -eq 0
check "brief carries the previous findings" grep -q "declined, evidence attached" "$FAKE_LOG/brief"

echo "== task"
setup task
run "$work/bin" "$base" HEAD 1
check "without a task the brief has no task section" sh -c '! grep -q "^## The Task" "$1"' _ "$FAKE_LOG/brief"
printf '### Move the files\n\n1. Only the package line changes.\n' >"$work/task.md"
run "$work/bin" --task "$work/task.md" "$base" HEAD 1
check "with a task exits 0" test $? -eq 0
check "brief carries the task" grep -q "Only the package line changes." "$FAKE_LOG/brief"
check "task comes before the answer format" sh -c 'awk "/^## The Task/{t=NR} /^## Answer Format/{a=NR} END{exit !(t && t<a)}" "$1"' _ "$FAKE_LOG/brief"
run "$work/bin" --task "$work/missing.md" "$base" HEAD 1
check "missing task file exits 2" test $? -eq 2
run "$work/bin" --task "$work/task.md" "$base" HEAD 2 "$work/previous.md"
check "task with PREVIOUS exits 0" test $? -eq 0
check "brief carries both" sh -c 'grep -q "Only the package line" "$1" && grep -q "declined, evidence attached" "$1"' _ "$FAKE_LOG/brief"

[ "$failures" -eq 0 ]
