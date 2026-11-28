#!/usr/bin/env bash
# Print a GitHub token with delete/admin rights to stdout, and nothing else.
#
#   T=$("$GO/scripts/gh-admin-token.sh") || exit 1
#   GH_TOKEN=$T gh ...          # one command
#   curl -H "Authorization: Bearer $T" https://api.github.com/...
#
# First match wins:
#   1. the env var named by profile admin_token.env (default GH_ADMIN_TOKEN)
#   2. profile admin_token.command (a command that prints the token)
#   3. $GH_ADMIN_TOKEN_REF or profile admin_token.op_ref, read with `op read`
# Never echo the token or write it into a repo. Never fall back to `gh auth refresh`.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
profile="$("$here/profile-path.sh" 2>/dev/null || true)"

get() {  # get <key>  -> value of admin_token.<key> from the profile, or empty
  [ -n "$profile" ] || return 0
  python3 -I -c 'import json,sys
d=json.load(open(sys.argv[1])).get("admin_token") or {}
v=d.get(sys.argv[2]); print(v if isinstance(v,str) else "")' "$profile" "$1"
}

fail() {
  echo "gh-admin-token: $1" >&2
  echo "Set \$GH_ADMIN_TOKEN, or admin_token.command / admin_token.op_ref in the github-ops profile (references/profile.md)." >&2
  echo "Do NOT fall back to 'gh auth refresh -s delete_repo'." >&2
  exit "$2"
}

var="$(get env)"; var="${var:-GH_ADMIN_TOKEN}"
if [ -n "${!var:-}" ]; then printf '%s' "${!var}"; exit 0; fi

cmd="$(get command)"
if [ -n "$cmd" ]; then
  token="$(bash -c "$cmd" 2>/dev/null || true)"
  if [ -n "$token" ]; then printf '%s' "$token"; exit 0; fi
  echo "gh-admin-token: admin_token.command printed nothing; trying op_ref" >&2
fi

ref="${GH_ADMIN_TOKEN_REF:-$(get op_ref)}"
[ -n "$ref" ] || fail "no token configured." 5
command -v op >/dev/null 2>&1 || fail "the 1Password CLI (op) is not installed." 2
errf="$(mktemp)"; trap 'rm -f "$errf"' EXIT
token="$(op read "$ref" 2>"$errf")" || fail "op read failed: $(cat "$errf")" 3
[ -n "$token" ] || fail "op read returned an empty value." 4
printf '%s' "$token"
