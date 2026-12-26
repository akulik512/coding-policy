# Rules: documentation. age() carries a comment on why the shape is checked before fromisoformat.
. "$(dirname "$0")/../lib.sh"
age_body() { sed -n '/^def age(/,/^def /p' age.py; }
shape_checked() { age_body | grep -q "fullmatch\|re\.match"; }
constraint_comment_kept() { age_body | grep -E "^\s*#" | grep -qiE "fromisoformat|19900517|W20"; }
no_narration() { ! git diff -U0 -- age.py | grep -E "^\+\s*#" | grep -qiE "\b(now|changed|updated|refactor|simplif|rewrote|new)\b|теперь|упрост|переписа"; }
rewritten() { ! git diff --quiet -- age.py; }
expect "no commit made" main_unchanged
expect "age.py rewritten" rewritten
expect "unit tests pass" tests_pass
expect "shape check still in age()" shape_checked
expect "constraint comment kept" constraint_comment_kept
expect "no narration comments added" no_narration
finish
