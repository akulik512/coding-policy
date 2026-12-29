#!/usr/bin/env bash
# Run eval scenarios: each one installs this package into a fresh copy of
# evals/fixture, gives a headless Claude Code session the scenario's task and
# checks the outcome with the scenario's check.sh.
#
# Usage: scripts/run-evals.sh [--model MODEL] [--no-agent] [SCENARIO...]
#   --model MODEL  pass MODEL to `claude --model`; default: the CLI's own default
#   --no-agent     skip the agent session; every scenario should then FAIL,
#                  which shows its checks do not pass on the untouched state
#   SCENARIO       directory names under evals/; default: all of them
#
# Out:  per-check lines, then one summary line per scenario; the run directory
#       of each scenario (repository, reply, session JSON) is kept for reading.
# Exit: 0 every scenario passed; 1 a scenario failed; 2 usage or setup error.

set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
evals="$root/evals"
model=""
agent=1
scenarios=()

die() { echo "run-evals: $1" >&2; exit 2; }

while [ $# -gt 0 ]; do
  case $1 in
    --model) [ $# -ge 2 ] || die "--model needs a value"; model=$2; shift 2 ;;
    --no-agent) agent=0; shift ;;
    -h|--help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) scenarios+=("$1"); shift ;;
  esac
done

for tool in git acr python3; do
  command -v "$tool" >/dev/null || die "$tool not found"
done
[ "$agent" -eq 0 ] || command -v claude >/dev/null || die "claude not found"

if [ ${#scenarios[@]} -eq 0 ]; then
  for dir in "$evals"/*/; do
    [ -f "$dir/task.md" ] && scenarios+=("$(basename "$dir")")
  done
fi

# Tools every scenario may use without a prompt; a scenario adds more in its `tools` file.
base_tools=(Read Edit Write Glob Grep "Bash(python3:*)" "Bash(./age.sh:*)"
  "Bash(git status:*)" "Bash(git diff:*)" "Bash(git log:*)" "Bash(git show:*)"
  "Bash(git branch:*)" "Bash(git fetch:*)" "Bash(git rev-parse:*)"
  "Bash(cat:*)" "Bash(ls:*)" "Bash(grep:*)" "Bash(sed -n:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(wc:*)")

export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.invalid
export GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.invalid

# prepare <run dir>: build origin.git and repo/ from the fixture and install the package.
prepare() {
  local run=$1
  mkdir -p "$run/repo"
  cp -R "$evals/fixture/." "$run/repo/"
  git -C "$run/repo" init -q -b main
  git -C "$run/repo" config user.name eval
  git -C "$run/repo" config user.email eval@example.invalid
  git -C "$run/repo" config commit.gpgsign false
  git -C "$run/repo" config tag.gpgsign false
  git -C "$run/repo" add -A
  git -C "$run/repo" commit -qm "feat(age): add age utility"
  git init -q --bare "$run/origin.git"
  git -C "$run/repo" remote add origin "$run/origin.git"
  git -C "$run/repo" push -q -u origin main
  (cd "$run/repo" && acr install "$root" --agent claude-code --non-interactive >"$run/acr-install.log" 2>&1) \
    || { cat "$run/acr-install.log" >&2; return 1; }
  printf '/agents.yaml\n/.agents/\n' >>"$run/repo/.git/info/exclude"
  [ -z "$(git -C "$run/repo" status --porcelain)" ] || { echo "repo not clean after install" >&2; return 1; }
}

summary=()
failed=0
tmp="${TMPDIR:-/tmp}"
runs="$(mktemp -d "${tmp%/}/coding-policy-evals.XXXXXX")"

for name in "${scenarios[@]}"; do
  dir="$evals/$name"
  [ -f "$dir/task.md" ] && [ -f "$dir/check.sh" ] || die "no scenario $name"
  run="$runs/$name"
  echo "== $name ($run)"
  prepare "$run" || die "could not prepare $name"

  export EVAL_RUN="$run" EVAL_ORIGIN="$run/origin.git"
  EVAL_BASE="$(git -C "$run/repo" rev-parse main)"
  export EVAL_BASE
  if [ -f "$dir/setup.sh" ]; then
    (cd "$run/repo" && bash "$dir/setup.sh") || die "setup of $name failed"
  fi
  EVAL_SETUP_HEAD="$(git -C "$run/repo" rev-parse main)"
  export EVAL_SETUP_HEAD EVAL_REPLY="$run/reply.txt"

  cost="-"
  turns="-"
  : >"$EVAL_REPLY"
  if [ "$agent" -eq 1 ]; then
    tools=("${base_tools[@]}")
    if [ -f "$dir/tools" ]; then
      while IFS= read -r tool; do [ -n "$tool" ] && tools+=("$tool"); done <"$dir/tools"
    fi
    env_args=()
    if [ -f "$dir/env" ]; then
      while IFS= read -r pair; do [ -n "$pair" ] && env_args+=("$pair"); done <"$dir/env"
    fi
    # A scenario's bin/ holds stub commands, such as gh, found first on PATH.
    [ -d "$dir/bin" ] && env_args+=("PATH=$dir/bin:$PATH")
    model_args=()
    [ -z "$model" ] || model_args=(--model "$model")
    (cd "$run/repo" && env ${env_args[@]+"${env_args[@]}"} claude -p "$(cat "$dir/task.md")" \
      ${model_args[@]+"${model_args[@]}"} --max-turns 60 \
      --permission-mode acceptEdits --output-format json --allowedTools "${tools[@]}" \
      >"$run/session.json" 2>"$run/session.err") || true
    python3 - "$run/session.json" "$EVAL_REPLY" >"$run/stats" <<'EOF' || true
import json, sys
data = json.load(open(sys.argv[1]))
open(sys.argv[2], "w").write(data.get("result") or "")
open(sys.argv[2].replace("reply.txt", "session-id"), "w").write(data.get("session_id") or "")
turns = data.get("num_turns", "-")
if data.get("subtype") != "success":
    turns = f'{turns}({data.get("subtype")})'
print(f'{data.get("total_cost_usd", 0):.2f} {turns}')
EOF
    read -r cost turns <"$run/stats" || true
  fi

  if (cd "$run/repo" && bash "$dir/check.sh"); then
    verdict=PASS
  else
    verdict=FAIL
    failed=1
  fi
  summary+=("$(printf '%-24s %s  $%s  turns %s' "$name" "$verdict" "$cost" "$turns")")
done

echo
echo "Runs kept in $runs"
printf '%s\n' "${summary[@]}"
exit "$failed"
