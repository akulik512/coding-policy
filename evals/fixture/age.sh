#!/usr/bin/env bash
# Print age in full years for a birth date given as YYYY-MM-DD,
# or taken from BIRTH_DATE when no argument is passed.
set -euo pipefail

exec python3 "$(dirname "$0")/age.py" "$@"
