---
name: delete-repo
description: Delete one or more GitHub repos (and their clean local clones) over REST with an admin token: resolve renames first, confirm the exact list, verify 404 after. Never gh auth refresh.
---

# Delete GitHub repos

Use for any repo deletion, one or a batch. Other skills that end in "delete the old repo"
hand off here. Auth: `references/auth.md` (admin token; `gh repo delete` needs `delete_repo`,
which the `gh` login usually lacks, and **`gh auth refresh` is never the fix**).

## Inputs

- **Repos**: `owner/name` (bare name → `owners.default`).
- **Local clones**: delete matching clean, pushed clones too? Default yes; others are kept.

## Steps

1. Token: `T=$("$GO/scripts/gh-admin-token.sh") || exit 1` (`$GO` = `${CLAUDE_PLUGIN_ROOT}`,
   else profile `plugin_root`). Fail fast without one.

2. **Resolve every name.** A renamed repo's old slug answers a redirect; a DELETE sent to it
   answers `307` and deletes nothing.

   ```bash
   api=https://api.github.com
   for r in "${REPOS[@]}"; do
     body=$(curl -sL -H "Authorization: Bearer $T" -H "Accept: application/vnd.github+json" "$api/repos/$r")
     code=$(curl -sL -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $T" "$api/repos/$r")
     printf '%s\t%s\t%s\n' "$r" "$code" "$(jq -r '[.full_name,.visibility,.archived,.pushed_at,(.permissions.admin|tostring)]|@tsv' <<<"$body" 2>/dev/null)"
   done
   ```

   `full_name` ≠ asked: a redirect; show both, never delete the renamed repo on the strength
   of its old name. `404`: absent or invisible, drop and report. `403`: policy, drop and
   report. `permissions.admin` false: the delete will fail, report now.

3. **Local clones** whose `origin` is the canonical repo:

   ```bash
   find <repos_root> -maxdepth 5 -name .git -prune 2>/dev/null | while read -r g; do
     d=${g%/.git}; u=$(git -C "$d" remote get-url origin 2>/dev/null) || continue; echo "$d	$u"
   done | grep -iE "[:/]<owner>/<name>(\.git)?$"
   ```

   Per hit: `git status --porcelain` (dirty), `git fetch -q && git log --branches --not
   --remotes --oneline` (unpushed), `git stash list`. Any of these: **keep the clone** unless
   the user names that path. After the remote is gone, "unpushed" means "the only copy".

4. **Confirm the exact list.** One table: canonical name, asked-as, visibility, last push,
   archived, clone path and state. An earlier general "yes, clean up" does not confirm the
   resolved list; anything added later needs its own yes.

5. Delete by canonical name:

   ```bash
   curl -s -o /dev/null -w '%{http_code}' -X DELETE -H "Authorization: Bearer $T" \
     -H "Accept: application/vnd.github+json" "$api/repos/$full_name"
   ```

   `204` deleted, `403` policy (body says which), `404` gone or invisible, `307` redirected
   name (back to step 2).

6. Verify: GET must now return `404`. A 204 is the request's verdict, not the repo's state.
7. Remove only the clones confirmed in step 4 that are still clean. `unset T`.

## Output

```json
[{"asked": "alex-dev/Old-Name", "canonical": "alex-dev/New-Name", "delete_status": 204,
  "verify_status": 404, "local_clone": "~/code/New-Name", "local_action": "removed"}]
```

`local_action`: `removed`, `kept-dirty`, `kept-unpushed`, `kept-by-request`, `none-found`.
Irreversible from here (GitHub support can sometimes restore within 90 days; don't rely on
it). Name any marketplace, index or deployment that now points at nothing.
