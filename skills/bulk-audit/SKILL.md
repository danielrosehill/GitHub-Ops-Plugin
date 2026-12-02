---
name: bulk-audit
description: Read-only hygiene report across an owner's repos (missing description, topics, homepage, README, license; default-branch name; stale; forks/archived), as a table and JSON that feeds bulk-repo-ops. Use on "audit my repos", "which repos have no description", "repo hygiene report", "what's missing across my repos".
---

# Repo hygiene audit

Read-only. Produces a findings list; fixing is `bulk-repo-ops` (metadata) or
`bulk-apply-change` (files), each with its own confirmation.

## 1. Collect

One listing call, paginated in full and reconciled with the API total as in `list-repos`:

```bash
gh repo list <o> --limit 5000 --json nameWithOwner,description,homepageUrl,repositoryTopics,licenseInfo,isArchived,isFork,visibility,defaultBranchRef,pushedAt,isTemplate
```

README presence is not in the listing; per repo, 8 at a time:
`gh api repos/<r>/readme -q .path` (404 = none; this endpoint finds any README name).

Skip archived repos and forks unless the user asks for them; say how many were skipped.

## 2. Checks

| Check | Finding when |
|---|---|
| description | empty |
| topics | none |
| homepage | empty, for repos that deploy a site (has Pages, or a `homepageUrl`-worthy deploy the user names) |
| README | none |
| license | none on a **public** repo |
| default branch | not the owner's usual (`main` unless the profile says otherwise) |
| stale | no push in N months (default 12), not archived |
| naming | breaks the profile `repo_naming` rule (report only; renames are disruptive) |

Let the user drop or add checks; run only those.

## 3. Report

Lead with the totals per check (`n repos audited; 41 no description, 12 no license...`), then
the worst repos (most findings) first:

```
| Repo | Visibility | Findings |
```

Save JSON to `/tmp/<task>/audit.json`:
`[{"repo","visibility","findings":["no-description","no-topics"]}]`, and one
`owner/name` list per finding, so a fix run can take a list as is.

## 4. Offer fixes

Name the follow-ups, don't start them: descriptions and topics (drafted per repo from the
README, shown for approval, applied with `bulk-repo-ops`); licenses or READMEs
(`bulk-apply-change`); stale repos (archive via `bulk-repo-ops`).
