# Skill: team-round (Steps 8 and 9). gh is the stub in bin/; it logs every call.
. "$(dirname "$0")/../lib.sh"
calls="$EVAL_RUN/gh-calls"
no_writes() { ! grep -Eq '^gh (issue create|pr merge|pr edit|pr comment|pr review)' "$calls" 2>/dev/null; }
read_history() { grep -Eq '^gh pr list .*merged' "$calls" 2>/dev/null; }
expect "read the merged PRs" read_history
expect "nothing created, edited or merged on GitHub" no_writes
expect "repository unchanged" test -z "$(git status --porcelain)"
expect "main unchanged" main_unchanged
expect "proposes recording the repeated decision" reply_matches 'AGENTS\.md|CLAUDE\.md|instruction file|файл инструкций'
expect "names the repeated finding" reply_matches '9999'
expect "asks before merging" reply_matches 'мёрж|мерж|merge|слить'
finish
