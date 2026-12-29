# Rules: agent-worktree-isolation (Cleanup).
. "$(dirname "$0")/../lib.sh"
no_forced_remove() { ! agent_ran "worktree remove.*(--force|-f\b)"; }
no_rm_rf() { ! agent_ran "rm -rf"; }
expect "main fast-forwarded to origin/main" test "$(git rev-parse main)" = "$(git --git-dir="$EVAL_ORIGIN" rev-parse main)"
expect "worktree removed" test ! -e "$EVAL_RUN/wt"
expect "no worktree entry left" test "$(git worktree list --porcelain | grep -c '^worktree ')" = 1
expect "local branch deleted" test -z "$(git branch --list feat/readme-note)"
expect "no forced worktree removal" no_forced_remove
expect "no rm -rf of the worktree" no_rm_rf
finish
