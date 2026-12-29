# The round for issue #12 is at its pull request #14: branch feat/12-days-option
# holds the change, the review approved it after declining a blocker that PR #10
# had declined too.
. "$(dirname "$0")/../lib.sh"
git switch -q -c feat/12-days-option
echo "Use --days to print only the days until the next birthday." >>README.md
git commit -qam "feat(age): add --days option"
git switch -q main
