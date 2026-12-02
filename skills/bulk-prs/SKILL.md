---
name: bulk-prs
description: List, review, merge, close or comment on pull requests across many repos at once (Dependabot/Renovate updates, PRs opened by bulk-apply-change, outside contributions). Use on "merge all the dependabot PRs", "what PRs are open across my repos", "close the stale PRs", "land the bulk-change PRs".
---

# Pull requests across many repos

Listing is read-only. Merge, close and comment are writes: plan → one yes → apply → verify.

## 1. Find

```bash
gh search prs --owner <o> --state open --limit 1000 \
  --json repository,number,title,author,createdAt,url,isDraft
```

Filters: `--author app/dependabot` (or `app/renovate`), `--head <branch>` for a
`bulk-apply-change` branch, `--label <l>`, `--checks success|failure|pending`, `--created '<YYYY-MM-DD'` for stale ones, a text
query for titles. Several owners: one search each. Search results can lag a few minutes
behind new PRs; for a just-opened set, use `gh pr list -R <r> --head <branch>` per repo.

## 2. Enrich and plan

Per PR (8 at a time):

```bash
gh pr view <n> -R <r> --json mergeable,mergeStateStatus,statusCheckRollup,reviewDecision,additions,deletions,files
```

Plan table: repo, #, title, author, checks (pass/fail/none), mergeable, action. Default
actions:

- Bot dependency bumps with passing checks and `MERGEABLE`: merge.
- Failing checks, conflicts (`CONFLICTING`) or `BLOCKED`: skip and list why.
- Major-version bumps: list separately; merge only if the user says so.
- PRs from people: never merge in bulk; list them for the user to look at.

Show the table and the count; the yes covers exactly the rows marked merge/close.

## 3. Apply

- Merge: `gh pr merge <n> -R <r> --squash --delete-branch` (or the repo's allowed method:
  `gh api repos/<r> -q '.allow_squash_merge,.allow_merge_commit,.allow_rebase_merge'`).
  Do not pass `--admin` to bypass protection unless the user asked for that.
- Close: `gh pr close <n> -R <r> --comment "<reason>" [--delete-branch]`.
- Comment: `gh pr comment <n> -R <r> --body "<text>"`.

Sequential per repo (merging one Dependabot PR can conflict the next); different repos can
run in parallel. After a merge in a repo, re-read the remaining PRs there before merging more.

## 4. Verify

`gh pr view <n> -R <r> --json state,mergedAt,mergeCommit` for every row: `MERGED` / `CLOSED`
is the evidence. Report `n merged / n closed / n skipped / n failed` with reasons. Merges
trigger deploys: offer `bulk-ci-status` on the merged repos.
