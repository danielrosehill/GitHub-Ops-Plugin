---
name: master-repo-consolidate
description: Bring a project's existing repos (app, site, API, plugin) under one master repo as submodules, retire the loose clones safely and repoint shortcuts. Use on "create some order", "central repo for X", "add these as submodules".
---

# Consolidate existing repos under a master repo

The project already has several atomic repos. This gathers them into one master repo as
submodules. Every repo, history and deployment stays as it is. To fold several repos into
**one successor** instead, that is a different job (merge histories, retire the rest).

Read `references/master-repo.md` and the profile (`references/profile.md`) first.

## 1. Inventory

- **Look for an existing master first** (`master_repo.examples`, a repo named per
  `name_pattern`, a local folder with a `.gitmodules`). Refresh it rather than starting a
  parallel one: then this is `master-repo-add-component` per missing repo.
- Find the components: local folders under `repos_root`, the user's list, `gh search repos
  <subject> --owner <owner>`, and what serves each domain or app (a deployment project may
  name its repo). Several sites served from one repo are one submodule.
- For each, record `full_name` (resolve renames with `repo-exists`), default branch,
  visibility, and the local clone path if any.
- Propose: master name (`name_pattern`), visibility, the component table (repo, role,
  submodule path, branch), and the shortcut name. Wait for a yes.

## 2. Build

```bash
gh repo create <owner>/<Master> --<visibility> --clone   # or init locally and push, as in master-repo-new
cd <Master>
"$GO/scripts/add-submodule.sh" <owner>/<Repo> <submodule_dir>/<role>   # per component
```

`$GO` is `${CLAUDE_PLUGIN_ROOT}`, else the profile's `plugin_root`. Write `README.md` and
`CLAUDE.md` from `templates/master-repo/` (no `{{` left), commit, push.

## 3. Retire the old clones (destructive: per clone, with approval)

The submodules become the only working copies. Before removing each old clone, check it;
`git status` alone misses most of this:

- **Local commits:** `git rev-list --count --branches --not --remotes` must be 0, and
  `git stash list` empty. Otherwise push first (with the user's yes) or hold it back.
- **Uncommitted work**, including modified tracked files: copy them into the submodule
  folder deliberately. `rsync --ignore-existing` silently skips modified tracked files.
  Leave the work uncommitted in its new place and list it in the report.
- **Gitignored files that exist nowhere else** (`.env*`, local config, raw assets, deploy
  links such as `.vercel/`): copy across everything except rebuildable folders
  (`node_modules`, `dist`, `build`, `.venv`, `.next`, `.gradle`).
- **Privacy:** an untracked file in a public repo's clone may be private. Read it and keep
  it out of anything that gets committed.
- **In use?** Check `/proc/*/cwd` (Linux) or `lsof +D <dir>` for dev servers and agent
  sessions, and whether commits are still arriving. Hold a live clone back and tell the
  user. Never stop their processes unasked.

Show the per-clone verdict table (remove / hold back + reason) and get the user's yes.
Removing the folder an agent session runs in breaks its shell: empty it with
`find <dir> -mindepth 1 -delete` and remove the directory last.

## 4. Repoint

- If `shortcut.command` is set: move each component's existing shortcut to its submodule
  path, and add one for the master.
- Update docs that state where things live (the user's notes, a repo index). Skills and docs
  should name a repo and a path inside it, not a machine path; don't chase every mention.
- If the project has an agent plugin, include it as a component, and point its docs at
  `master-repo-sync` for the commit-and-bump routine.

## Report

Components and their paths, clones removed, clones held back and why, uncommitted work that
moved, shortcuts changed. Say that pointers go stale between bumps and that this affects
nothing in production.
