"""Compute age in full years from a YYYY-MM-DD birth date."""

import calendar
import json
import os
import re
import sys
from collections.abc import Mapping
from datetime import date


def age(birth: str, today: date) -> int:
    """Return the number of full years between ``birth`` and ``today``.

    A 29 February birthday counts as reached on 28 February in non-leap years,
    the last day of the birth month.
    """
    invalid = ValueError(
        f"invalid birth date {birth!r}: pass a real date as YYYY-MM-DD, e.g. 1990-05-17"
    )
    # fromisoformat also accepts forms like 19900517 or 1990-W20-4, so check the shape first.
    if not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", birth):
        raise invalid
    try:
        born = date.fromisoformat(birth)
    except ValueError:
        raise invalid from None
    if born > today:
        raise ValueError(
            f"birth date {birth} is after today ({today.isoformat()}): pass today's date or an earlier one"
        )
    birthday = (born.month, born.day)
    if birthday == (2, 29) and not calendar.isleap(today.year):
        birthday = (2, 28)
    had_birthday = (today.month, today.day) >= birthday
    return today.year - born.year - (0 if had_birthday else 1)


def days_until_birthday(birth: str, today: date) -> int:
    """Return the number of days from ``today`` to the next birthday, 0 on the birthday itself.

    A 29 February birthday falls on 28 February in non-leap years, as in ``age``.
    """
    born = date.fromisoformat(birth)

    def birthday_in(year: int) -> date:
        last_day = calendar.monthrange(year, born.month)[1]
        return date(year, born.month, min(born.day, last_day))

    birthday = birthday_in(today.year)
    if birthday < today:
        birthday = birthday_in(today.year + 1)
    return (birthday - today).days


def main(argv: list[str], today: date, env: Mapping[str, str]) -> int:
    """Print the age for the date in ``argv``, or in ``BIRTH_DATE`` without an argument."""
    if argv == ["--help"]:
        print("usage: age.sh [--json] YYYY-MM-DD (or set BIRTH_DATE=YYYY-MM-DD)")
        return 0
    if argv == ["--version"]:
        print("1.0")
        return 0
    as_json = argv[:1] == ["--json"]
    if as_json:
        argv = argv[1:]
    if len(argv) == 1:
        birth, source = argv[0], ""
    elif not argv and "BIRTH_DATE" in env:
        birth, source = env["BIRTH_DATE"], "BIRTH_DATE: "
    else:
        print("usage: age.sh [--json] YYYY-MM-DD (or set BIRTH_DATE=YYYY-MM-DD)", file=sys.stderr)
        return 2
    try:
        years = age(birth, today)  # validates birth, so it must run before days_until_birthday
        if as_json:
            days = days_until_birthday(birth, today)
            print(json.dumps({"age": years, "days_until_birthday": days}))
        else:
            print(years)
    except ValueError as error:
        print(f"error: {source}{error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:], date.today(), os.environ))
