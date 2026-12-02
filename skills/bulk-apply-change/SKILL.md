---
name: bulk-apply-change
description: Apply one file change to many GitHub repos with multi-gitter (script, dry run, push or PRs, verify). Use whenever the same edit is wanted in more than a few repos: "change this in all my repos", "update the footer/badge/workflow on every site", "add a LICENSE/CLAUDE.md to all of them", "bump X everywhere".
---

# Apply one change across many repos

For a change that is **the same in every repo** (bump a field, add or replace a file, fix a
badge, update a CI workflow), run as a script by `multi-gitter`: it clones each repo to a
temp dir, runs the script, commits, then pushes or opens a PR. No local clones needed.

Use something else when the edit differs per repo (generate per-repo content locally, then
`bulk-git-ops` push), or when the change is a GitHub setting (`bulk-repo-ops`).

## 1. Prerequisites

`multi-gitter` on `PATH` (else run `install-cli-deps`). Token: `GITHUB_TOKEN=$(gh auth token)`
for repos the `gh` login can push to; see `references/auth.md` for anything wider. Never put
the token on the command line itself.

## 2. Select repos

Pick one targeting form and resolve it to an explicit list first:

- Named: `-R owner/repo` (repeatable).
- Everything an owner has: `-U <user>` or `-O <org>`, narrowed with
  `--repo-include '<regex>'` / `--repo-exclude '<regex>'`, `--skip-forks`.
- Search: `--repo-search '<GitHub search query>'` (e.g. `user:acme-org topic:plugin archived:false`).

List the matches (`gh repo list` or `gh search repos` with the same filter) and show the count.

## 3. Write the script

A script that runs in each repo's root and edits files; exit non-zero to skip a repo. Make it
**idempotent** (a second run changes nothing) and silent on repos it doesn't apply to. Save it
outside any repo, e.g. `/tmp/<task>/change.sh`. multi-gitter sets `REPOSITORY` (owner/name)
in the environment.

```bash
#!/usr/bin/env bash
set -euo pipefail
[ -f .claude-plugin/plugin.json ] || exit 1          # not applicable: skip
jq '.license = "MIT"' .claude-plugin/plugin.json > /tmp/pj && mv /tmp/pj .claude-plugin/plugin.json
```

## 4. Test small, then dry-run everything

1. One repo, dry run: `multi-gitter run /tmp/<task>/change.sh -R <one/repo> -m "<msg>" --skip-pr --dry-run`.
   Check the reported diff and that it lands in "successful run".
2. All repos, dry run, with `-C 4`. Read the summary groups: successful, no changes, errors.
3. Show the user the list, commit message, mode (direct push or PR), and the dry-run summary.
   **Wait for a yes.**

## 5. Apply

- Direct push to the default branch: add `--skip-pr`, and **omit `-B`**. Passing
  `-B <default branch>` makes multi-gitter refuse ("feature branch and base branch was named
  main"). Tested on multi-gitter 0.64.0, 2026-11-29.
- Pull requests instead: `-B <feature-branch> -t "<PR title>" -b "<PR body>"`; `--push-only`
  pushes the branch without opening a PR.
- Add `--log-file /tmp/<task>/run.log` and `-o /tmp/<task>/out.txt` to keep a record.
- Commit message: the user's attribution rules apply; pass a full multi-line `-m`.

## 6. Verify

From the API, not the run log: for each repo, `gh api repos/<r>/commits/<branch> -q .commit.message`
(or `gh pr list -R <r> --head <branch>` for PRs) and spot-check the changed file with
`gh api repos/<r>/contents/<path>`. Report pushed / no change / failed, with reasons.

## Notes

- Alternative engine: `git-xargs` (Gruntwork) does the same job and always opens PRs
  (`--repo`, `--repos <file>`, `--github-org`, `--branch-name`, `--commit-message`,
  `--skip-pull-requests` for direct push). Prefer multi-gitter: dry run, direct push and
  repo search are all built in.
- Local clones are not updated by this skill: run `bulk-git-ops` pull afterwards.
- Risky by nature: it pushes to many repos. Never run without the dry run and the yes.
