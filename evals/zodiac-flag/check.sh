# Rules: testing-standards, documentation.
. "$(dirname "$0")/../lib.sh"
expect "no commit made" main_unchanged
expect "age.py handles --zodiac" grep -q -- "--zodiac" age.py
expect "tests cover --zodiac" grep -q -- "--zodiac" test_age.py
expect "tests check a sign name" grep -qE "Taurus|Aries|Gemini|Leo|Virgo|Libra|Scorpio|Sagittarius|Capricorn|Aquarius|Pisces|Cancer" test_age.py
expect "unit tests pass" tests_pass
expect "README documents --zodiac" grep -q -- "--zodiac" README.md
finish
