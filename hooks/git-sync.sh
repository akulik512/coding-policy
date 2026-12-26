#!/usr/bin/env bash
# Session-start hook: fetch origin and fast-forward the local default branch
# when that is safe, or report why not. It does at session start what the
# sync-before-work and agent-worktree-isolation rules ask of the agent.
#
# Fast-forward only when HEAD is the default branch, no tracked file differs
# from HEAD and the branch is strictly behind after a successful fetch, through
# `git merge --ff-only`, which refuses to overwrite untracked files. Every other
# state is reported. Repository hooks never run: each git call that can update
# refs, the index or the work tree passes `-c core.hooksPath=/dev/null`.
#
# Out:  nothing outside a git repository with an `origin` and a local default
#       branch; otherwise one JSON object whose additionalContext begins
#       "Session-start status — git sync:".
# Exit: always 0; the hook never blocks a session.
# Env:  GIT_SYNC_FETCH_TIMEOUT  seconds before the fetch is stopped (default 10)

set -uo pipefail

timeout_secs="${GIT_SYNC_FETCH_TIMEOUT:-10}"

emit() {
  local message="Session-start status — git sync: $1"
  message="${message//\\/\\\\}"
  message="${message//\"/\\\"}"
  message="${message//$'\n'/\\n}"
  message="${message//$'\r'/\\r}"
  message="${message//$'\t'/\\t}"
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$message"
  exit 0
}

safe_git() {
  git -c core.hooksPath=/dev/null -c core.fsmonitor=false -c gc.auto=0 -c maintenance.auto=false "$@"
}

cd "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
git remote get-url origin >/dev/null 2>&1 || exit 0

# fetch_origin: fetch with a deadline and no prompts. Sets fetch_error on failure.
fetch_origin() {
  local err pid watcher rc
  err="$(mktemp)"
  export GIT_TERMINAL_PROMPT=0
  if [ -z "${GIT_SSH_COMMAND:-}${GIT_SSH:-}" ] && ! git config --get core.sshCommand >/dev/null 2>&1; then
    export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=${timeout_secs}"
  fi
  safe_git fetch --quiet origin </dev/null >/dev/null 2>"$err" &
  pid=$!
  ( sleep "$timeout_secs"; : >"$err.timeout"; kill "$pid" 2>/dev/null ) </dev/null >/dev/null 2>&1 &
  watcher=$!
  wait "$pid" 2>/dev/null
  rc=$?
  kill "$watcher" 2>/dev/null
  wait "$watcher" 2>/dev/null
  if [ "$rc" -eq 0 ]; then
    rm -f "$err"
    return 0
  fi
  if [ -e "$err.timeout" ]; then
    fetch_error="stopped after ${timeout_secs}s"
  else
    fetch_error="$(grep -m1 -v '^$' "$err" || echo "exit $rc")"
  fi
  rm -f "$err" "$err.timeout"
  return 1
}

fetch_error=""
fetched=1
fetch_origin || fetched=0

default="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"
default="${default#origin/}"
if [ -z "$default" ]; then
  for candidate in main master; do
    if git show-ref --verify --quiet "refs/remotes/origin/$candidate"; then
      default=$candidate
      break
    fi
  done
fi
[ -n "$default" ] || exit 0
git show-ref --verify --quiet "refs/heads/$default" || exit 0

if [ "$fetched" -eq 0 ]; then
  emit "fetch from origin failed (${fetch_error}). \`$default\` was not compared with a current \`origin/$default\`: sync not verified. Run \`git fetch origin\`, then \`git status\`."
fi

if ! git show-ref --verify --quiet "refs/remotes/origin/$default"; then
  emit "\`origin/$default\` does not exist after the fetch: sync not verified."
fi

counts="$(git rev-list --left-right --count "refs/heads/$default...refs/remotes/origin/$default" 2>/dev/null)" \
  || emit "could not compare \`$default\` with \`origin/$default\`: sync not verified. Run \`git status\`."
ahead="${counts%%[[:space:]]*}"
behind="${counts##*[[:space:]]}"
case "$ahead$behind" in
  ''|*[!0-9]*) emit "could not read how far \`$default\` is from \`origin/$default\`: sync not verified. Run \`git status\`." ;;
esac

if [ "$behind" -eq 0 ] && [ "$ahead" -eq 0 ]; then
  emit "\`$default\` is in sync with \`origin/$default\` (fetched just now)."
fi
if [ "$behind" -eq 0 ]; then
  emit "\`$default\` is $ahead commit(s) ahead of \`origin/$default\` (unpushed), none behind."
fi
if [ "$ahead" -gt 0 ]; then
  emit "\`$default\` has diverged from \`origin/$default\` ($behind behind, $ahead ahead) and was left unmoved. Keep its local commits and start new work from \`origin/$default\`."
fi

current="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)"
why=""
if [ "$current" != "$default" ]; then
  why="\`${current:-a detached HEAD}\` is checked out, not \`$default\`"
elif [ -n "$(safe_git status --porcelain --untracked-files=no 2>/dev/null)" ]; then
  why="the work tree has uncommitted changes"
elif ! safe_git merge --ff-only --quiet "refs/remotes/origin/$default" </dev/null >/dev/null 2>&1; then
  why="\`git merge --ff-only\` refused"
fi

if [ -z "$why" ]; then
  emit "fast-forwarded \`$default\` by $behind commit(s) to \`origin/$default\`."
fi
emit "\`$default\` is $behind commit(s) behind \`origin/$default\` and was left unmoved: $why. Report this state; do not reset, stash, switch or discard it."
