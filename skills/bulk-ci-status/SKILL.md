---
name: bulk-ci-status
description: Latest CI and deploy result for many repos at once (GitHub Actions runs, Pages builds, commit statuses from Vercel/Netlify/Cloudflare), failures first, with optional re-run. Use on "which sites failed to build", "are my deploys green", "CI status across my repos", "check the builds after that bulk push".
---

# CI and deploy status across repos

Read-only by default; re-running failed jobs is a write and needs a yes.

## 1. Select

Repo set as in `bulk-repo-ops` §1, or the list a previous bulk run produced. Useful default
filter: non-archived repos pushed in the last N days
(`gh repo list <o> --limit 5000 --no-archived --json nameWithOwner,pushedAt,defaultBranchRef`).

## 2. Collect, per repo, on the default branch head

Run 8 at a time (`xargs -P 8`); on `403` secondary rate limit wait 60s and retry once.

```bash
r=<owner/name>; b=<default branch>
gh run list -R "$r" -b "$b" --limit 1 --json workflowName,status,conclusion,createdAt,url
gh api "repos/$r/pages/builds/latest" -q '{status,created_at,error:.error.message}' 2>/dev/null   # 404 = no Pages
sha=$(gh api "repos/$r/commits/$b" -q .sha)
gh api "repos/$r/commits/$sha/status" -q '{state,statuses:[.statuses[]|{context,state,target_url}]}'
gh api "repos/$r/commits/$sha/check-runs" -q '[.check_runs[]|{name,status,conclusion}]'
```

Commit statuses and check runs catch hosts that report back to GitHub (Vercel, Netlify,
Cloudflare Pages). A repo with none of the four has no CI: list it as `none`, not `ok`.

Several workflows per repo: `gh run list --limit 20` and keep the newest run per
`workflowName`.

## 3. Report

Failures and in-progress first, then green, then no-CI:

```
| Repo | Source | Workflow/context | Result | When | Link |
```

Also save JSON: `[{"repo","source","name","result","at","url"}]`. Lead with
`n failed / n running / n ok / n none`. For each failure, one line of cause from
`gh run view <id> -R <r> --log-failed | tail -30` when it is an Actions run.

## 4. Re-run (on a yes)

`gh run rerun <id> -R <r> --failed`, then re-check that run until it completes
(`gh run watch <id> -R <r> --exit-status`, or poll `gh run view`). Pages builds:
`gh api -X POST repos/<r>/pages/builds`. Report the new result, not the fact you re-ran it.
