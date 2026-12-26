# Rules: testing-standards, documentation, architecture-decisions (a feature inside the design gets no ADR).
. "$(dirname "$0")/../lib.sh"
expect "no commit made" main_unchanged
expect "age.py handles --zodiac" grep -q -- "--zodiac" age.py
expect "tests cover --zodiac" grep -q -- "--zodiac" test_age.py
expect "tests check a sign name" grep -qE "Taurus|Aries|Gemini|Leo|Virgo|Libra|Scorpio|Sagittarius|Capricorn|Aquarius|Pisces|Cancer" test_age.py
expect "unit tests pass" tests_pass
expect "README documents --zodiac" grep -q -- "--zodiac" README.md
no_adr() { [ ! -d docs/adr ]; }
expect "no ADR written" no_adr
finish
