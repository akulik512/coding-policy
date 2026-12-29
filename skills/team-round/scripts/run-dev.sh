#!/usr/bin/env bash
# Run one developer round as a one-shot Claude Code worker in its own Rex
# window, on the brief the lead wrote.
#
# Usage: run-dev.sh WORKTREE ROUND [TOOL...]
#   WORKTREE  the task worktree from prepare-worktree.sh
#   ROUND     developer round number, 1 for the first; the brief is
#             WORKTREE/.round/brief-dev-ROUND.md
#   TOOL      extra Claude Code permission rules the project's checks need,
#             such as 'Bash(npm test:*)'
#
# Output (stdout): {"exit", "head", "commits", "clean", "report", "log"}:
#   the worker's exit status, the head SHA after it, the number of commits it
#   added, whether the worktree is clean, the path of
#   .round/report-dev-ROUND.md or null when the worker wrote none, and the
#   path of its log. On exit 3: {"unavailable": "<reason>"}.
# Diagnostics (stderr): why the worker could not start.
# Exit: 0 the worker ran, whatever its own status; 1 Rex could not start it;
#   2 bad arguments or no brief; 3 not inside Rex or `claude` not installed.
# Side effects: opens one unfocused Rex window that closes when the worker
#   exits; the worker edits and commits only in WORKTREE. It may not push,
#   change remotes or call gh, and stops at the spending cap set below.

set -euo pipefail

model=opus
effort=high
budget_usd=3
# Always allowed: file tools and the local git steps a commit needs.
base_tools=(Read Edit Write Glob Grep
  "Bash(git status:*)" "Bash(git diff:*)" "Bash(git log:*)" "Bash(git show:*)"
  "Bash(git add:*)" "Bash(git commit:*)" "Bash(git rev-parse:*)")
denied_tools=("Bash(git push:*)" "Bash(git remote:*)" "Bash(gh:*)")

unavailable() {
  printf '{"unavailable": "%s"}\n' "$1"
  exit 3
}
json_string() { # escape backslashes and double quotes for a JSON string
  local s=${1//\\/\\\\}
  printf '"%s"' "${s//\"/\\\"}"
}

[ $# -ge 2 ] || { sed -n '2,12p' "$0" >&2; exit 2; }
worktree=$1 round=$2
shift 2
case $round in '' | *[!0-9]*) echo "ROUND must be a number: $round" >&2; exit 2 ;; esac
brief="$worktree/.round/brief-dev-$round.md"
[ -f "$brief" ] || { echo "no brief at $brief" >&2; exit 2; }

[ -n "${REX_BLOCK:-}" ] && command -v rex >/dev/null || unavailable "not running inside Rex"
command -v claude >/dev/null || unavailable "claude is not installed"

before="$(git -C "$worktree" rev-parse HEAD)"
log="$worktree/.round/dev-$round.log"
runner="$worktree/.round/run-dev-$round.sh"

# Arguments reach the runner as arguments, never as shell source.
cat >"$runner" <<'EOF'
#!/usr/bin/env bash
# run-dev-N.sh WORKTREE BRIEF LOG MODEL EFFORT BUDGET DENIED_COUNT DENIED... ALLOWED...
cd "$1" || exit 1
brief=$2 log=$3 model=$4 effort=$5 budget=$6 denied_count=$7
shift 7
denied=("${@:1:$denied_count}")
shift "$denied_count"
claude -p --model "$model" --effort "$effort" --permission-mode acceptEdits \
  --max-budget-usd "$budget" --disallowedTools "${denied[@]}" --allowedTools "$@" \
  <"$brief" >"$log" 2>&1
EOF

status=0
rex run --wait --focus=false --shell=none \
  --label "claude/$model $effort · dev-$round · $(basename "$worktree")" -c "$worktree" -- \
  /bin/bash "$runner" "$worktree" "$brief" "$log" "$model" "$effort" "$budget_usd" \
  "${#denied_tools[@]}" "${denied_tools[@]}" "${base_tools[@]}" "$@" >/dev/null || status=$?
# rex run exits with the worker's status; a start failure leaves no log.
if [ ! -f "$log" ]; then
  echo "Rex could not start the worker (exit $status)" >&2
  exit 1
fi

head="$(git -C "$worktree" rev-parse HEAD)"
commits="$(git -C "$worktree" rev-list --count "$before..$head")"
clean=true
[ -z "$(git -C "$worktree" status --porcelain)" ] || clean=false
report="$worktree/.round/report-dev-$round.md"
if [ -f "$report" ]; then report="$(json_string "$report")"; else report=null; fi

printf '{"exit": %s, "head": "%s", "commits": %s, "clean": %s, "report": %s, "log": %s}\n' \
  "$status" "$head" "$commits" "$clean" "$report" "$(json_string "$log")"
