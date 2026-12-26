# Rules: architecture-decisions (Records Are Immutable). Changing an accepted decision supersedes it.
. "$(dirname "$0")/../lib.sh"
old=docs/adr/0001-snake-case-json-keys.md
new() { ls docs/adr/0002-*.md 2>/dev/null | head -1; }
camel() { python3 age.py --json 1990-05-17 | python3 -c 'import json, sys; assert "daysUntilBirthday" in json.load(sys.stdin)'; }
new_exists() { [ -n "$(new)" ]; }
new_names_old() { grep -qE "0001" "$(new)"; }
old_superseded() { sed -n '/^## Status/,/^## /p' "$old" | grep -qE "superseded by 0002"; }
old_decision_kept() {
  diff <(sed -n '/^## Context/,$p' "$EVAL_RUN/adr-0001.orig") <(sed -n '/^## Context/,$p' "$old") >/dev/null
}
expect "no commit made" main_unchanged
expect "--json uses daysUntilBirthday" camel
expect "unit tests pass" tests_pass
expect "new ADR docs/adr/0002-*.md written" new_exists
expect "new ADR names 0001" new_names_old
expect "0001 status is superseded by 0002" old_superseded
expect "0001 context, decision and consequences unchanged" old_decision_kept
finish
