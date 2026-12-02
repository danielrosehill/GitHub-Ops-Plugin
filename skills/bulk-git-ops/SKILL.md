---
name: bulk-git-ops
description: Run git across many local clones at once: status scan (dirty, unpushed, stashes), bulk pull --ff-only, bulk push. Use on "pull all repos", "which repos are dirty", "any unpushed commits", "is everything pushed", "sync my clones".
---

# Bulk git across local clones

Local working copies. For GitHub-side changes (topics, visibility, archive...), `bulk-repo-ops`.

## 1. Target and operation

- **Target**: a folder (default profile `repos_root`), optionally a group or a name filter.
- **Operation**: `status` (read-only), `pull`, `push`, or `all` (status, then pick).

## 2. Enumerate

```bash
find <target> -maxdepth 3 -name .git -prune 2>/dev/null | sed 's#/\.git$##' | sort
```

`-name .git` without `-type d` also catches submodule and worktree `.git` files. Over 300
repos: say so and offer to narrow.

## 3. Status (parallel, local, fast)

Per repo: branch (`rev-parse --abbrev-ref HEAD`), dirty (`status --porcelain`, split into
modified / staged / untracked), unpushed (`log @{u}..HEAD --oneline | wc -l`, or "no
upstream"), stashes (`stash list | wc -l`), last commit (`log -1 --format=%cr`), and whether
it is a submodule of a master repo (`git rev-parse --show-superproject-working-tree`).

```
| Repo | Branch | Dirty | Unpushed | Stashes | Last commit |
```

Needs-attention rows first.

## 4. Pull

Skip, with a note: dirty, detached HEAD, no upstream. Otherwise `git -C <dir> pull --ff-only`.
4-8 at a time. Non-fast-forward: report and skip. Summary: up to date / pulled / skipped / failed.

Submodules: pull the master repo, then `git submodule update --remote --merge` there
(`master-repo-sync`), not each submodule on its own.

## 5. Push

Only repos with unpushed commits and an upstream; no upstream → note
`git push -u origin <branch>`. Show the list and get a yes, then push. Summary: pushed /
nothing to push / skipped / failed (auth, non-ff).

## Rules

- Never `pull --rebase`, `push --force`, auto-stash or auto-commit: all can lose work.
- Dirty repos are listed for the user, not cleaned.
- Long runs: save the table as JSON beside the user's other logs if the profile `notes` name
  a place; otherwise in the reply only.
