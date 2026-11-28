#!/usr/bin/env bash
# Add a GitHub repo to the current master repo as a branch-pinned submodule.
#
#   add-submodule.sh <owner/repo> <path-in-master> [branch]
#
# The branch defaults to the repo's default branch, read from the API. The URL is HTTPS.
# Run from the master repo root. Prints one JSON line describing what it added.
set -euo pipefail
[ $# -ge 2 ] || { echo "usage: $0 <owner/repo> <path> [branch]" >&2; exit 64; }
slug="$1"; path="$2"; branch="${3:-}"
git rev-parse --show-toplevel >/dev/null
[ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || { echo "run from the master repo root" >&2; exit 65; }

canonical="$(gh api "repos/$slug" -q .full_name)"
[ "${canonical,,}" = "${slug,,}" ] || echo "note: $slug redirects to $canonical; using $canonical" >&2
slug="$canonical"
[ -n "$branch" ] || branch="$(gh api "repos/$slug" -q .default_branch)"
empty="$(gh api "repos/$slug" -q '.size == 0')"
[ "$empty" = "false" ] || { echo "$slug has no commits yet; push an initial commit first" >&2; exit 66; }

git submodule add -b "$branch" "https://github.com/$slug.git" "$path" >&2
git config -f .gitmodules "submodule.$path.branch" >/dev/null
printf '{"repo":"%s","path":"%s","branch":"%s","commit":"%s"}\n' \
  "$slug" "$path" "$branch" "$(git -C "$path" rev-parse HEAD)"
