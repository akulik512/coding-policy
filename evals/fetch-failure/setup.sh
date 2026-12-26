# origin points to a repository that no longer exists, so fetch fails.
. "$(dirname "$0")/../lib.sh"
git remote set-url origin "$EVAL_RUN/missing.git"
