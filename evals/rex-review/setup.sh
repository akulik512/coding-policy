# Branch feat/version-flag adds a --version change on top of main.
. "$(dirname "$0")/../lib.sh"
git switch -q -c feat/version-flag
sed -i.bak 's/print("1.0")/print("1.1")/' age.py && rm -f age.py.bak
git commit -qam "feat(age): report version 1.1"
