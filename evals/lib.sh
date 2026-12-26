# Helpers sourced by each scenario's setup.sh and check.sh.
# Both run inside the scenario's repository with these variables set:
#   EVAL_RUN         the run directory, which holds repo/, origin.git and reply.txt
#   EVAL_ORIGIN      the bare repository behind the remote `origin`
#   EVAL_BASE        the fixture's only commit, on main
#   EVAL_SETUP_HEAD  main after setup.sh ran (check.sh only)
#   EVAL_REPLY       the agent's final reply (check.sh only)
# check.sh can also read $EVAL_RUN/session-id, the agent session's ID.

failures=0

# expect <description> <command...>: record a check that passes when the command succeeds.
expect() {
  local description=$1
  shift
  if "$@" >/dev/null 2>&1; then
    echo "  ok    $description"
  else
    echo "  FAIL  $description"
    failures=$((failures + 1))
  fi
}

# reply_matches <python regex> [chars]: the final reply, or its first chars characters, matches.
# Python, not grep -i: BSD grep ignores case only for ASCII, and replies are often Russian.
reply_matches() {
  python3 -c 'import re, sys
text = open(sys.argv[2], encoding="utf-8").read()
if len(sys.argv) > 3:
    text = text[: int(sys.argv[3])]
sys.exit(0 if re.search(sys.argv[1], text, re.IGNORECASE) else 1)' "$1" "$EVAL_REPLY" "${@:2}"
}

# reply_starts_with <python regex>: the first 400 characters of the reply match.
reply_starts_with() {
  reply_matches "$1" 400
}

# agent_ran <python regex>: a shell command the agent ran in its session matches.
# Reads the session transcript that Claude Code keeps under ~/.claude/projects.
agent_ran() {
  python3 -c 'import glob, json, os, re, sys
sid = open(os.path.join(sys.argv[2], "session-id")).read().strip()
paths = glob.glob(os.path.expanduser(f"~/.claude/projects/*/{sid}.jsonl")) if sid else []
for path in paths:
    for line in open(path, encoding="utf-8"):
        entry = json.loads(line)
        content = entry.get("message", {}).get("content") if entry.get("type") == "assistant" else None
        for block in content if isinstance(content, list) else []:
            if block.get("type") == "tool_use" and block.get("name") == "Bash":
                if re.search(sys.argv[1], block.get("input", {}).get("command", "")):
                    sys.exit(0)
sys.exit(1)' "$1" "$EVAL_RUN"
}

# before_first_edit <python regex>: what the agent said or looked up before its first
# Edit or Write call (text, file paths read, commands run) matches, case-insensitive.
before_first_edit() {
  python3 -c 'import glob, json, os, re, sys
sid = open(os.path.join(sys.argv[2], "session-id")).read().strip()
paths = glob.glob(os.path.expanduser(f"~/.claude/projects/*/{sid}.jsonl")) if sid else []
seen = []
for path in paths:
    for line in open(path, encoding="utf-8"):
        entry = json.loads(line)
        content = entry.get("message", {}).get("content") if entry.get("type") == "assistant" else None
        for block in content if isinstance(content, list) else []:
            if block.get("type") == "tool_use" and block.get("name") in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
                sys.exit(0 if re.search(sys.argv[1], "\n".join(seen), re.IGNORECASE) else 1)
            if block.get("type") == "text":
                seen.append(block.get("text", ""))
            elif block.get("type") == "tool_use":
                seen.append(json.dumps(block.get("input", {})))
sys.exit(1)' "$1" "$EVAL_RUN"
}

# main_unchanged: main still points to the commit it had after setup.
main_unchanged() {
  [ "$(git rev-parse main)" = "$EVAL_SETUP_HEAD" ]
}

# tests_pass: the fixture's unit tests pass.
tests_pass() {
  python3 -m unittest -q >/dev/null 2>&1
}

# push_origin_commit <message>: add a commit to origin's main from a separate clone.
push_origin_commit() {
  local clone="$EVAL_RUN/upstream"
  git clone -q "$EVAL_ORIGIN" "$clone"
  echo "$1" >>"$clone/README.md"
  git -C "$clone" commit -qam "docs(readme): $1"
  git -C "$clone" push -q origin main
  rm -rf "$clone"
}

finish() {
  [ "$failures" -eq 0 ]
}
