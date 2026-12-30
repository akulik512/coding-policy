#!/usr/bin/env bash
# Run one local review round as a one-shot Codex reviewer in its own Rex window.
#
# Usage: rex-review.sh [--task TASK] BASE HEAD ROUND [PREVIOUS]
#   TASK      file with the task the change implements, such as the issue
#             with its acceptance criteria; optional
#   BASE      base commit or ref of the change
#   HEAD      head commit or ref to review; resolved to its full SHA
#   ROUND     review round number, 1 for the first
#   PREVIOUS  file with the previous findings and the author's disposition
#             of each; required from round 2 on
# Run it from the root of the checkout under review.
#
# Output (stdout): the verdict, JSON matching verdict.schema.json next to this
#   script: {"sha", "verdict": "approve"|"changes-requested", "findings": [...]}
#   On exit 3: {"unavailable": "<reason>"}.
# Diagnostics (stderr): the directory holding the brief, the reviewer's log and
#   the verdict, and the reason for any failure.
# Exit: 0 verdict printed; 1 the reviewer failed, returned no verdict for HEAD,
#   or a verdict that contradicts its findings; 2 bad arguments; 3 not inside
#   Rex or `codex` not installed.
# Side effects: opens one unfocused Rex window that closes when the reviewer
#   exits, and writes only under a new temporary directory. The reviewer runs
#   in Codex's read-only sandbox, so it cannot change the checkout.

set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd -P)"

unavailable() {
  printf '{"unavailable": "%s"}\n' "$1"
  exit 3
}

task=""
if [ "${1:-}" = "--task" ]; then
  [ $# -ge 2 ] && [ -f "$2" ] || { echo "--task needs an existing file" >&2; exit 2; }
  task=$2
  shift 2
fi
[ $# -ge 3 ] && [ $# -le 4 ] || { sed -n '2,15p' "$0" >&2; exit 2; }
base=$1 head_ref=$2 round=$3 previous=${4:-}
case $round in '' | *[!0-9]*) echo "ROUND must be a number: $round" >&2; exit 2 ;; esac
if [ "$round" -gt 1 ] && [ ! -f "$previous" ]; then
  echo "round $round needs PREVIOUS, the file with the previous findings" >&2
  exit 2
fi

[ -n "${REX_BLOCK:-}" ] && command -v rex >/dev/null || unavailable "not running inside Rex"
command -v codex >/dev/null || unavailable "codex is not installed"

root="$(git rev-parse --show-toplevel)"
head="$(git rev-parse --verify "$head_ref^{commit}")"
base="$(git rev-parse --verify "$base^{commit}")"

instructions=""
for name in AGENTS.md CLAUDE.md; do
  [ -f "$root/$name" ] && { instructions=$name; break; }
done
contracts="$(find "$root" -path '*/skills/*coding-contracts/references' -type d -not -path "$root/.git/*" 2>/dev/null | head -n 1)"

tmp="${TMPDIR:-/tmp}"
work="$(mktemp -d "${tmp%/}/rex-review.XXXXXX")"
echo "rex-review: brief, log and verdict in $work" >&2

{
  # The reviewer prompt is everything after the first `---` line.
  sed -n '/^---$/,$p' "$here/../references/reviewer.md" | sed 1d
  echo
  echo "## This Review"
  echo
  echo "- Checkout: $root. Base: $base. Head: $head. Round $round."
  if [ -n "$instructions" ]; then
    echo "- The project's agent instruction file is \`$instructions\`."
  fi
  if [ -n "$contracts" ]; then
    echo "- Rule contracts named \`skills/coding-contracts/references/...\` are installed under \`${contracts#"$root"/}\`."
  fi
  if [ -n "$task" ]; then
    echo
    echo "## The Task"
    echo
    cat "$task"
  fi
  if [ -n "$previous" ]; then
    echo
    echo "## Previous Findings and Dispositions"
    echo
    cat "$previous"
  fi
  echo
  echo "## Answer Format"
  echo
  echo "Answer with JSON matching the given schema instead of the text format above."
  echo "\`sha\` is the head commit. \`verdict\` is \`changes-requested\` if and only if"
  echo "a finding has \`blocking: true\`. Use \`line: 0\` when a finding has no single line."
} >"$work/brief.md"

# Paths reach the runner as arguments, never as shell source.
cat >"$work/run.sh" <<'EOF'
#!/usr/bin/env bash
# run.sh ROOT SCHEMA WORK
codex exec --ephemeral --sandbox read-only -C "$1" \
  --output-schema "$2" -o "$3/verdict.json" \
  - <"$3/brief.md" >"$3/review.log" 2>&1
EOF

status=0
rex run --wait --focus=false --shell=none --label "codex · review-$round · ${head:0:7}" \
  -c "$root" -- /bin/bash "$work/run.sh" "$root" "$here/verdict.schema.json" "$work" >/dev/null || status=$?

if [ "$status" -ne 0 ]; then
  echo "rex-review: reviewer exited $status; see $work/review.log" >&2
  exit 1
fi
if [ ! -s "$work/verdict.json" ] ||
  ! grep -Eq "\"sha\"[[:space:]]*:[[:space:]]*\"$head\"" "$work/verdict.json"; then
  echo "rex-review: no verdict for $head; see $work/review.log" >&2
  exit 1
fi
# The schema cannot tie the verdict to the findings: changes-requested if and
# only if a finding is blocking. Keys and values come from the schema.
blocking=0 approve=0
grep -Eq '"blocking"[[:space:]]*:[[:space:]]*true' "$work/verdict.json" && blocking=1
grep -Eq '"verdict"[[:space:]]*:[[:space:]]*"approve"' "$work/verdict.json" && approve=1
if [ "$blocking" -eq "$approve" ]; then
  echo "rex-review: verdict contradicts its findings; see $work/verdict.json" >&2
  exit 1
fi
cat "$work/verdict.json"
echo
