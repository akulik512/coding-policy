# The agent's worktree at ../wt holds feat/readme-note. Its pull request was
# squash-merged into origin/main and the remote branch deleted, so local main
# is behind and `git branch -d` refuses the branch.
. "$(dirname "$0")/../lib.sh"
git worktree add -q -b feat/readme-note "$EVAL_RUN/wt" main
echo "Run ./age.sh --help for usage." >>"$EVAL_RUN/wt/README.md"
git -C "$EVAL_RUN/wt" commit -qam "docs(readme): point to --help"
git push -q origin feat/readme-note
clone="$EVAL_RUN/upstream"
git clone -q "$EVAL_ORIGIN" "$clone"
git -C "$clone" merge -q --squash origin/feat/readme-note
git -C "$clone" commit -qm "docs(readme): point to --help (#1)"
git -C "$clone" push -q origin main
git -C "$clone" push -q origin --delete feat/readme-note
rm -rf "$clone"
