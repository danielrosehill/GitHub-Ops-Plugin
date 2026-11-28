#!/usr/bin/env bash
# Print the path of the github-ops profile (references/profile.md). Exit 1 if there is none.
set -euo pipefail
for p in \
  "${GITHUB_OPS_PROFILE:-}" \
  "${CLAUDE_USER_DATA:+$CLAUDE_USER_DATA/github-ops/profile.json}" \
  "$HOME/.claude-user-data/github-ops/profile.json" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/github-ops/profile.json"; do
  if [ -n "$p" ] && [ -f "$p" ]; then printf '%s\n' "$p"; exit 0; fi
done
echo "github-ops: no profile found (see references/profile.md; run the configure skill)" >&2
exit 1
