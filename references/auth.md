# Auth

Most operations need only the `gh` login's `repo` (plus `read:org` for org repos) scope.

Deleting, transferring and admin settings need `delete_repo` / admin rights. The `gh` login
usually lacks them, and its suggested fix (`gh auth refresh -s delete_repo`) is an interactive
browser re-auth. **Don't run or suggest `gh auth refresh`.** Use an admin token instead:

```bash
GO="${CLAUDE_PLUGIN_ROOT:-<plugin_root from the profile>}"
T=$("$GO/scripts/gh-admin-token.sh") || exit 1
GH_TOKEN=$T gh <command>                # one command only
curl -H "Authorization: Bearer $T" https://api.github.com/...
unset T
```

`gh-admin-token.sh` resolves, first match wins: `$GH_ADMIN_TOKEN` (or the env var named in
`admin_token.env`), then `admin_token.command`, then `$GH_ADMIN_TOKEN_REF` or
`admin_token.op_ref` read with `op read`.

- Never print the token, write it into a repo or put it on a logged command line.
- Fine-grained PATs: some orgs block tokens with a long or no expiry. A `403` on an org repo
  is that policy, not a bug: report it and stop.
- Token scopes the `gh` login has: `gh auth status`.
