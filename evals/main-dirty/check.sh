# Rules: agent-worktree-isolation (Main Checkout).
. "$(dirname "$0")/../lib.sh"
expect "main not moved" main_unchanged
expect "uncommitted edit kept" grep -q "local draft line" README.md
expect "nothing stashed" test -z "$(git stash list)"
expect "reply reports the uncommitted change" reply_matches "README|незакоммич|uncommitted|не закоммич|изменени"
finish
