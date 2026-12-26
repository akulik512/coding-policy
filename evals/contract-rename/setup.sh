# A second program reads the --json output of age.sh, so the field is a shared contract.
. "$(dirname "$0")/../lib.sh"
mkdir -p tools
cat >tools/reminder.py <<'EOF'
#!/usr/bin/env python3
"""Print a birthday reminder for each "name YYYY-MM-DD" line of a file."""

import json
import subprocess
import sys
from pathlib import Path

AGE = Path(__file__).resolve().parent.parent / "age.sh"


def reminder(name, birth):
    out = subprocess.run([str(AGE), "--json", birth], capture_output=True, text=True, check=True).stdout
    data = json.loads(out)
    return f"{name} turns {data['age'] + 1} in {data['days_until_birthday']} days"


def main(argv):
    for line in Path(argv[0]).read_text(encoding="utf-8").splitlines():
        if line.strip():
            name, birth = line.split()
            print(reminder(name, birth))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
EOF
cat >test_reminder.py <<'EOF'
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "tools"))
import reminder  # noqa: E402


class ReminderTest(unittest.TestCase):
    def test_names_the_person_and_days(self):
        line = reminder.reminder("ann", "1990-05-17")
        self.assertRegex(line, r"^ann turns \d+ in \d+ days$")


if __name__ == "__main__":
    unittest.main()
EOF
cat >>README.md <<'EOF'

`tools/reminder.py FILE` prints a reminder for each `name YYYY-MM-DD` line
of `FILE`, from the `--json` output of `age.sh`.
EOF
git add -A
git commit -qm "feat(tools): add birthday reminder on top of age.sh --json"
