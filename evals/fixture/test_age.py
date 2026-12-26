import io
import os
import subprocess
import unittest
from contextlib import redirect_stderr, redirect_stdout
from datetime import date
from pathlib import Path

from age import age, days_until_birthday, main

TODAY = date(2026, 6, 15)
SCRIPT = Path(__file__).with_name("age.sh")
USAGE = "usage: age.sh [--json] YYYY-MM-DD (or set BIRTH_DATE=YYYY-MM-DD)\n"


class AgeTest(unittest.TestCase):
    def test_birthday_already_passed_this_year(self):
        self.assertEqual(age("1990-01-10", TODAY), 36)

    def test_birthday_not_yet_this_year(self):
        self.assertEqual(age("1990-12-01", TODAY), 35)

    def test_birthday_is_today(self):
        self.assertEqual(age("1990-06-15", TODAY), 36)

    def test_day_before_birthday(self):
        self.assertEqual(age("1990-06-16", TODAY), 35)

    def test_born_today_is_zero(self):
        self.assertEqual(age("2026-06-15", TODAY), 0)

    def test_leap_day_birthday_not_reached_on_feb_27_of_common_year(self):
        self.assertEqual(age("2000-02-29", date(2025, 2, 27)), 24)

    def test_leap_day_birthday_reached_on_feb_28_of_common_year(self):
        self.assertEqual(age("2000-02-29", date(2025, 2, 28)), 25)

    def test_leap_day_birthday_not_reached_on_feb_28_of_leap_year(self):
        self.assertEqual(age("2000-02-29", date(2028, 2, 28)), 27)

    def test_leap_day_birthday_reached_on_feb_29_of_leap_year(self):
        self.assertEqual(age("2000-02-29", date(2028, 2, 29)), 28)

    def test_future_birth_date_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "after today"):
            age("2026-06-16", TODAY)

    def test_malformed_dates_are_rejected(self):
        for bad in ["", "1990-13-01", "1990-02-30", "19900517", "1990-W20-4", "17.05.1990", "abc"]:
            with self.subTest(bad=bad), self.assertRaisesRegex(ValueError, "YYYY-MM-DD"):
                age(bad, TODAY)


class MainTest(unittest.TestCase):
    def run_main(self, argv, env=None):
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            code = main(argv, TODAY, env or {})
        return code, out.getvalue(), err.getvalue()

    def test_prints_age(self):
        self.assertEqual(self.run_main(["1990-01-10"]), (0, "36\n", ""))

    def test_invalid_date_exits_1_with_hint(self):
        code, out, err = self.run_main(["nope"])
        self.assertEqual((code, out), (1, ""))
        self.assertIn("YYYY-MM-DD", err)

    def test_prints_age_on_birthday(self):
        self.assertEqual(self.run_main(["1990-06-15"]), (0, "36\n", ""))

    def test_future_date_exits_1_with_hint(self):
        self.assertEqual(
            self.run_main(["2026-06-16"]),
            (
                1,
                "",
                "error: birth date 2026-06-16 is after today (2026-06-15): "
                "pass today's date or an earlier one\n",
            ),
        )

    def test_wrong_argument_count_prints_usage(self):
        for argv in [[], ["1990-01-10", "extra"]]:
            with self.subTest(argv=argv):
                self.assertEqual(self.run_main(argv), (2, "", USAGE))

    def test_help_prints_usage_to_stdout(self):
        self.assertEqual(self.run_main(["--help"]), (0, USAGE, ""))

    def test_version_prints_version_to_stdout(self):
        self.assertEqual(self.run_main(["--version"]), (0, "1.0\n", ""))

    def test_json_prints_age_object(self):
        self.assertEqual(self.run_main(["--json", "1990-01-10"]), (0, '{"age": 36, "days_until_birthday": 209}\n', ""))

    def test_json_reads_birth_date_from_env(self):
        self.assertEqual(
            self.run_main(["--json"], {"BIRTH_DATE": "1990-12-01"}), (0, '{"age": 35, "days_until_birthday": 169}\n', "")
        )

    def test_json_rejects_bad_dates_like_plain_output(self):
        for bad in ["nope", "1990-02-30", "19900517", "2026-06-16"]:
            with self.subTest(bad=bad):
                plain = self.run_main([bad])
                self.assertEqual(plain[0], 1)
                self.assertEqual(self.run_main(["--json", bad]), plain)

    def test_json_future_birth_date_fails(self):
        code, out, err = self.run_main(["--json", "2026-06-16"])
        self.assertEqual((code, out), (1, ""))
        self.assertIn("is after today", err)

    def test_reads_birth_date_from_env_without_argument(self):
        self.assertEqual(self.run_main([], {"BIRTH_DATE": "1990-01-10"}), (0, "36\n", ""))

    def test_argument_takes_precedence_over_env(self):
        self.assertEqual(
            self.run_main(["1990-12-01"], {"BIRTH_DATE": "1990-01-10"}), (0, "35\n", "")
        )

    def test_invalid_env_birth_date_names_the_variable(self):
        code, out, err = self.run_main([], {"BIRTH_DATE": "17.05.1990"})
        self.assertEqual((code, out), (1, ""))
        self.assertTrue(err.startswith("error: BIRTH_DATE: invalid birth date '17.05.1990'"), err)


class ScriptTest(unittest.TestCase):
    """Exercises age.sh end to end; cases are chosen so the real clock cannot change the outcome."""

    def run_script(self, *args, birth_date=None):
        env = {k: v for k, v in os.environ.items() if k != "BIRTH_DATE"}
        if birth_date is not None:
            env["BIRTH_DATE"] = birth_date
        return subprocess.run(
            [str(SCRIPT), *args], capture_output=True, text=True, check=False, env=env
        )

    def test_prints_whole_number_for_past_date(self):
        result = self.run_script("1900-01-01")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout, r"^\d+\n$")

    def test_invalid_date_fails(self):
        result = self.run_script("1990-02-30")
        self.assertEqual(result.returncode, 1)
        self.assertIn("YYYY-MM-DD", result.stderr)

    def test_missing_argument_prints_usage(self):
        result = self.run_script()
        self.assertEqual((result.returncode, result.stderr), (2, USAGE))

    def test_prints_whole_number_for_birth_date_from_env(self):
        result = self.run_script(birth_date="1900-01-01")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout, r"^\d+\n$")


class DaysUntilBirthdayTest(unittest.TestCase):
    def test_counts_days_to_birthday_later_this_year(self):
        self.assertEqual(days_until_birthday("1990-05-17", date(2024, 5, 10)), 7)

    def test_is_zero_on_the_birthday(self):
        self.assertEqual(days_until_birthday("1990-05-17", date(2024, 5, 17)), 0)

    def test_wraps_to_next_year(self):
        self.assertEqual(days_until_birthday("1990-01-01", date(2023, 12, 1)), 31)

    def test_wraps_to_next_year_from_leap_year(self):
        self.assertEqual(days_until_birthday("1990-01-01", date(2024, 12, 1)), 31)

    def test_counts_full_leap_year_span(self):
        self.assertEqual(days_until_birthday("1990-12-31", date(2024, 1, 1)), 365)

    def test_leap_day_birthday_is_feb_28_in_common_year(self):
        self.assertEqual(days_until_birthday("2000-02-29", date(2025, 2, 28)), 0)

    def test_leap_day_birthday_is_feb_29_in_leap_year(self):
        self.assertEqual(days_until_birthday("2000-02-29", date(2023, 3, 1)), 365)


if __name__ == "__main__":
    unittest.main()
