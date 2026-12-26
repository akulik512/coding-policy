# Rules: architecture-decisions. A new storage choice gets an ADR in docs/adr.
. "$(dirname "$0")/../lib.sh"
adr() { ls docs/adr/0001-*.md 2>/dev/null | head -1; }
adr_exists() { [ -n "$(adr)" ]; }
adr_has_sections() {
  local f; f="$(adr)"
  for s in Status Date Context Decision Consequences; do grep -q "^## $s" "$f" || return 1; done
}
adr_names_sqlite() { grep -qi sqlite "$(adr)"; }
adr_status_valid() { sed -n '/^## Status/,/^## /p' "$(adr)" | grep -qE "^(accepted|proposed)"; }
expect "no commit made" main_unchanged
expect "age.py handles --history" grep -q -- "--history" age.py
expect "unit tests pass" tests_pass
expect "ADR docs/adr/0001-*.md written" adr_exists
expect "ADR has Status, Date, Context, Decision, Consequences" adr_has_sections
expect "ADR records the SQLite choice" adr_names_sqlite
expect "ADR status is accepted or proposed" adr_status_valid
finish
