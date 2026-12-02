---
name: bulk-repo-ops
description: Apply one GitHub-side change to many repos: topics, descriptions, visibility, archive, rename, default branch, settings. Dry-run plan, one confirmation, verify each. Use whenever a settings or metadata change touches more than a few repos: "archive all X", "tag these repos", "add a description/homepage to all my sites", "turn off wikis everywhere", "rename these repos".
---

# Bulk GitHub repo operations

One change across a set of repos, done as **select → plan → confirm → apply → verify**.
Local git work across clones is `bulk-git-ops`; deletion is `delete-repo` (it has its own
safeguards).

## 1. Select

Build the set from: an explicit list; `gh repo list <owner> --limit 5000 --json ...` with a
filter (pull fully and reconcile as in `list-repos`); `gh search repos "<query>" --owner <o>
--limit 1000`; or the components of a master repo (`git config -f .gitmodules --get-regexp url`).
Resolve every entry to its canonical `full_name` (renames, `repo-exists`).

## 2. Plan (dry run)

A table: repo, current value, new value. Drop rows already at the target. Show the count. The
user's yes covers exactly this table.

| Operation | Read current | Apply |
|---|---|---|
| Add / remove topics | `gh api repos/<r> -q .topics` | `gh repo edit <r> --add-topic a,b` / `--remove-topic a` |
| Description / homepage | `.description`, `.homepage` | `gh repo edit <r> --description "..." --homepage <url>` |
| Visibility | `.visibility` | per repo, `set-repo-visibility` (going public needs its history sweep, per repo) |
| Archive / unarchive | `.archived` | `gh repo archive <r> --yes` / `gh repo unarchive <r> --yes` |
| Rename | `.full_name` | `gh repo rename <new> -R <r> --yes`, then fix local remotes and `.gitmodules` URLs |
| Default branch | `.default_branch` | `gh repo edit <r> --default-branch <b>` (branch must exist) |
| Features | `.has_issues`, `.has_wiki`, `.has_projects` | `gh repo edit <r> --enable-issues=false` etc. |
| Merge settings | `.allow_squash_merge` ... | `gh repo edit <r> --enable-squash-merge --delete-branch-on-merge` |
| Transfer | `.owner.login` | `GH_TOKEN=$T gh api -X POST repos/<r>/transfer -f new_owner=<o>` (admin token, `references/auth.md`) |

## 3. Apply

Sequentially or 4 at a time; back off on `403` secondary rate limits (wait 60s, retry once).
Log each result as you go so a partial run can resume.

## 4. Verify

Re-read the field for every repo from the API; exit codes don't count. Report:

```json
[{"repo": "alex-dev/Foo", "op": "add-topic", "before": ["cli"], "after": ["cli","github"], "ok": true}]
```

Lead with `n ok / n skipped / n failed`. Archiving and renaming break inbound links, CI
badges, submodule URLs and package references: name any you know of.
