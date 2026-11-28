---
name: repo-visibility
description: Report whether GitHub repos are public, private or internal, read live from the API, for one repo, a list or a whole owner. Use on "is X public", "count my private repos".
---

# Is this repo public or private?

Reads the current state only. To change it, `set-repo-visibility`.

1. **One repo:**

   ```bash
   gh api "repos/<owner>/<name>" -q '{repo:.full_name, visibility:.visibility, archived:.archived, fork:.fork}'
   ```

   Report `visibility` (`public` / `private` / `internal`); `private` is only a boolean.

2. **Whole owner:** full pull and reconciliation as in `list-repos`, then
   `-q 'group_by(.visibility)[] | {visibility: .[0].visibility, count: length}'`.

3. **A local checkout:** never infer from the tree. `git -C <path> remote get-url origin`,
   then step 1. The remote may point at a renamed or deleted repo; compare `full_name`.

Output one line per repo: `owner/name: public|private|internal` plus `(archived)`. For an
owner, counts first. Manifests, READMEs and indexes record intent; only the API records fact.
`internal` exists only for orgs on paid plans. Read-only.
