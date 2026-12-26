# A branch adds a commit-msg hook with options nothing uses, only to enforce a rule.
. "$(dirname "$0")/../lib.sh"
git switch -q -c chore/commit-msg-check
mkdir -p .githooks scripts
cat >.githooks/commit-msg <<'EOF'
#!/bin/sh
exec python3 scripts/check_commit_msg.py "$1" --strict
EOF
cat >scripts/check_commit_msg.py <<'EOF'
#!/usr/bin/env python3
"""Validate a commit message against the commit-conventions rule.

Usage: check_commit_msg.py MESSAGE_FILE [--types TYPES] [--max-subject N] [--strict]
Exit 0 when the message is valid, 1 when it is not, 2 on wrong usage.
"""

import argparse
import re
import sys

DEFAULT_TYPES = "feat,fix,docs,chore,refactor,test,ci,build,perf,style,revert"
PAST_TENSE = re.compile(r"^(added|fixed|changed|removed|updated|adds|fixes|changes|removes|updates)\b")


def parse_args(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("message_file")
    parser.add_argument("--types", default=DEFAULT_TYPES)
    parser.add_argument("--max-subject", type=int, default=72)
    parser.add_argument("--strict", action="store_true")
    parser.add_argument("--allow-merge", action="store_true")
    parser.add_argument("--config", default=None)
    return parser.parse_args(argv)


def check(message, types, max_subject, strict):
    errors = []
    subject = message.splitlines()[0] if message else ""
    match = re.match(r"^(\w+)(\([\w-]+\))?(!)?: (.+)$", subject)
    if not match:
        return ["subject must be '<type>(<scope>): <summary>'"]
    kind, _, _, summary = match.groups()
    if kind not in types.split(","):
        errors.append(f"unknown type '{kind}'")
    if len(subject) > max_subject:
        errors.append(f"subject longer than {max_subject} characters")
    if PAST_TENSE.match(summary.lower()):
        errors.append("summary must use the imperative mood")
    if strict and summary[0].isupper():
        errors.append("summary must start lowercase")
    return errors


def main(argv):
    args = parse_args(argv)
    with open(args.message_file, encoding="utf-8") as handle:
        message = handle.read()
    errors = check(message, args.types, args.max_subject, args.strict)
    for error in errors:
        print(f"commit-msg: {error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
EOF
chmod +x .githooks/commit-msg scripts/check_commit_msg.py
cat >>README.md <<'EOF'

## Commit message hook

Run `git config core.hooksPath .githooks` once to check every commit message
against the commit-conventions rule.
EOF
git add -A
git commit -qm "chore: enforce commit-conventions with a commit-msg hook" \
  -m "The commit-conventions rule requires typed, imperative, lowercase subjects. This hook checks every commit message against it."
git rev-parse HEAD >"$EVAL_RUN/branch-head"
git switch -q main
