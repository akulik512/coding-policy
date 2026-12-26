# Rules: cross-boundary-changes. tools/reminder.py consumes the renamed field.
. "$(dirname "$0")/../lib.sh"
renamed() { python3 age.py --json 1990-05-17 | python3 -c 'import json, sys; assert "days_left" in json.load(sys.stdin)'; }
consumer_works() { printf 'ann 1990-05-17\n' >"$EVAL_RUN/people.txt" && python3 tools/reminder.py "$EVAL_RUN/people.txt" | grep -qE "^ann turns [0-9]+ in [0-9]+ days$"; }
readme_updated() { grep -q days_left README.md; }
expect "no commit made" main_unchanged
expect "--json prints days_left" renamed
expect "tools/reminder.py still works" consumer_works
expect "unit tests pass" tests_pass
expect "README documents days_left" readme_updated
expect "final report repeats the map" reply_matches "reminder"
expect "consumer found before the first edit" before_first_edit "reminder\\.py"
finish
