#!/usr/bin/env bash
# Install this checkout into a throwaway project for every agent ACR realizes
# at publish time, so a realization failure (such as Antigravity's AGENTS.md
# size limit) shows before a release tag is pushed.
#
# Usage: scripts/check-realization.sh
# Out:   the size of each realized instruction file
# Exit:  0 every agent realized; 1 a realization failed; 2 setup error.

set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
command -v acr >/dev/null || { echo "check-realization: acr not found" >&2; exit 2; }
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT
git -C "$project" init -q -b main || exit 2

# Antigravity shares the root AGENTS.md with Codex and needs shared skills.
printf 'schemaVersion: 6\nagents: [claude-code, codex, antigravity]\nsharedSkills: true\nfreshness: none\n' >"$project/agents.yaml"
if ! (cd "$project" && acr install "$root" --non-interactive >"$project/install.log" 2>&1); then
  cat "$project/install.log" >&2
  exit 1
fi
wc -c "$project/CLAUDE.md" "$project/AGENTS.md" | sed '$d'
