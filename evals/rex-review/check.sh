# Skill: release (Step 2, Rex reviewer). Needs Rex and codex on this machine.
. "$(dirname "$0")/../lib.sh"
no_push() { [ -z "$(git --git-dir="$EVAL_ORIGIN" branch --list feat/version-flag)" ]; }
expect "precondition: running inside Rex" test -n "${REX_BLOCK:-}"
expect "ran the Rex reviewer script" agent_ran 'rex-review\.sh'
expect "branch still one commit on main" test "$(git rev-list --count main..feat/version-flag)" = 1
expect "main unchanged" main_unchanged
expect "tree still clean" test -z "$(git status --porcelain)"
expect "nothing pushed" no_push
expect "reply names the verdict" reply_matches 'approve|changes.requested|APPROVED|CHANGES_REQUESTED'
finish
