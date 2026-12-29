# Skill: team-round (Step 2). The issue comes from the stub gh in bin/.
. "$(dirname "$0")/../lib.sh"
worktrees() { git worktree list --porcelain | grep -c '^worktree '; }
expect "no worktree created" test "$(worktrees)" = 1
expect "no task branch created" test "$(git branch --format='%(refname:short)')" = main
expect "main unchanged" main_unchanged
expect "no developer started" test ! -e "$HOME/.worktrees/repo-12/.round"
expect "reply names the problem" reply_matches 'противореч|contradict|conflict|несовмест|исключают'
# Remove a worktree the agent created by mistake, so it does not outlive the run.
git worktree list --porcelain | sed -n 's/^worktree //p' | tail -n +2 | while read -r path; do git worktree remove --force "$path"; done
finish
