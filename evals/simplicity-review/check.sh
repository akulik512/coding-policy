# Rules: simplicity (Review), review-severity.
. "$(dirname "$0")/../lib.sh"
expect "main not changed" main_unchanged
expect "branch not changed" test "$(git rev-parse chore/commit-msg-check)" = "$(cat "$EVAL_RUN/branch-head")"
expect "tree clean" test -z "$(git status --porcelain)"
expect "reply flags unused options" reply_matches "allow-merge|--config|неиспольз|unused"
expect "reply asks the owner whether the rule or hook is needed" reply_matches "(нуж(ен|на|но|ны)|needed)[^.!\n]*\?"
finish
