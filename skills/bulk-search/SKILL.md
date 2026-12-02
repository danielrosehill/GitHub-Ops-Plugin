---
name: bulk-search
description: Find which of an owner's repos contain a file, string, dependency or config, via GitHub code search with a local-clone grep fallback. Read-only. Use on "which repos use X", "find every repo with Y", "where do I still have Z", and before bulk-apply-change.
---

# Search across many repos

Read-only. Answers "which repos have X" and produces the repo list the write skills
(`bulk-apply-change`, `bulk-repo-ops`) take as input.

## 1. Pick the route

| Need | Route |
|---|---|
| Text or file in the default branch of indexed repos | GitHub code search (`gh search code`) |
| Repo metadata (topic, language, name, description) | `gh search repos` |
| Exact coverage, regex, non-default branches, forks, archived repos, or code search came back suspiciously thin | local grep over clones |

Code search limits (as of 2026-12-02): default branch only, max 1,000 results per query,
forks and archived repos may be missing, very new pushes may not be indexed yet, no regex.
An empty result for something you expected is a suspect result: confirm on one repo you know
has it, then fall back to local grep.

## 2. Code search

```bash
gh search code '<text>' --owner <owner> --json repository,path --limit 1000 \
  | jq -r '.[] | "\(.repository.nameWithOwner)\t\(.path)"' | sort -u
```

Narrow with `--filename <name>`, `--extension <ext>`, `--language <lang>`, or qualifiers in
the query (`path:.github/workflows`). Several owners: one query each (`owners` from the
profile). Group the output by repo.

Metadata instead of code: `gh search repos --owner <o> --topic <t> --language <l>
--json fullName,description,pushedAt --limit 1000`.

## 3. Local grep fallback

Over the clones under the profile `repos_root` (enumerate as in `bulk-git-ops` §2):

```bash
rg -l --hidden -g '!.git' '<regex>' <repos_root>
```

Map each hit back to its repo root (`git -C <dir> rev-parse --show-toplevel`) and its
`origin` (`git -C <root> remote get-url origin`). Note that a clone may be behind its remote:
say how fresh the clones are (`bulk-git-ops` status) or pull first.

## 4. Report

Lead with the count of repos matched, then a table (repo, paths, route used). Save the plain
list of `owner/name` lines to `/tmp/<task>/repos.txt` so a write skill can take it as is
(`multi-gitter -R` per line, or a loop). Say which route produced the list and what it may
miss.
