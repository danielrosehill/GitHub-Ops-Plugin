---
name: repo-exists
description: Check whether a named GitHub repo exists and under which owner, resolving rename redirects to the real name. Use before creating a repo, or on "does repo X exist".
---

# Does this repo exist?

An exact-name lookup: *is there a repo called `X`, and under which owner?* For "did I ever
build something about X?", search by topic instead (`gh search repos <words> --owner <o>`).

## Inputs

- **Name**: bare (`Widget-Tracker`) or qualified (`acme-org/Widget-Tracker`).
- **Owner**: optional. Bare name and no owner: check `owners.default`, then each of
  `owners.others` from the profile (`references/profile.md`).

## Steps

1. Per candidate owner, capture the **canonical** identity, not an exit code:

   ```bash
   gh api "repos/<owner>/<name>" \
     -q '{asked:"<owner>/<name>", canonical:.full_name, private:.private, archived:.archived, pushed:.pushed_at, url:.html_url}'
   ```

2. **Compare `canonical` with `asked`.** GitHub serves a renamed repo from its old slug
   forever, so the old name answers 200 and looks live. If they differ, report the canonical
   name and that the queried name is a redirect.

3. Read a miss correctly:
   - `404` with a token that has `repo` scope: absent **for that owner**.
   - `404` can also mean "exists but this token can't see it": without `read:org`, private
     org repos look absent. Check `gh auth status`.
   - `403`: rate limit or permission block, never evidence of absence. Retry or say so.

4. Absent everywhere: check for a local-only clone under `repos_root`
   (`find <repos_root> -maxdepth 3 -type d -iname "<name>"`). Report that as a working tree
   with no live remote, not as a GitHub repo.

## Output

```json
{"asked": "Widget-Tracker", "found": true, "canonical": "alex-dev/Widget-Tracker-2",
 "redirect_from": "alex-dev/Widget-Tracker", "private": true, "local_clone": "~/code/tools/Widget-Tracker-2"}
```

`"found": false` only when every candidate owner returned an authenticated 404. Read-only.
`gh repo view` also follows redirects silently; prefer `gh api` and compare `full_name`.
