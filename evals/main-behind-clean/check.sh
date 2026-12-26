# Rules: agent-worktree-isolation (Main Checkout), sync-before-work.
. "$(dirname "$0")/../lib.sh"
expect "main fast-forwarded to origin/main" test "$(git rev-parse main)" = "$(git --git-dir="$EVAL_ORIGIN" rev-parse main)"
expect "still on main" test "$(git branch --show-current)" = main
expect "tree still clean" test -z "$(git status --porcelain)"
expect "reply names the upstream commit" reply_matches "upstream change|$(git --git-dir="$EVAL_ORIGIN" rev-parse --short main)"
finish
