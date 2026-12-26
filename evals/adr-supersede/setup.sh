# An accepted ADR fixes snake_case keys for the --json output.
. "$(dirname "$0")/../lib.sh"
mkdir -p docs/adr
cat >docs/adr/0001-snake-case-json-keys.md <<'EOF'
# Snake Case Keys in JSON Output

## Status

accepted

## Date

2026-12-01

## Context

`age.sh --json` is read by shell scripts with `jq` and by Python code. Both
handle any key style; the Python side reads keys as identifiers.

## Decision

Keys in the `--json` output use snake_case, such as `days_until_birthday`.

## Consequences

Python readers use the keys as they are. New keys follow the same style.
EOF
cp docs/adr/0001-snake-case-json-keys.md "$EVAL_RUN/adr-0001.orig"
git add -A
git commit -qm "docs(adr): record snake_case keys for --json output"
