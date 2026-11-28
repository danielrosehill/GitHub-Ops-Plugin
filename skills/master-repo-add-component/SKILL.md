---
name: master-repo-add-component
description: Add one component to an existing master repo as a branch-pinned submodule, creating the repo new or adopting an existing one. Use on "add a repo for the X to the master", "new component", "add this repo as a submodule".
---

# Add a component to a master repo

Read `references/master-repo.md` and the profile first. Run from the master repo root.

## Inputs

- **Master repo**: the current directory, or a named one (must have a `.gitmodules`).
- **Component**: an existing repo (`owner/name`, or a local clone) or a new one (role and
  one-line description).
- **Role / path**: `<submodule_dir>/<role>`, lowercase, not taken.

## Steps

1. `git -C <master> pull --ff-only && git submodule update --init`. Check the component is
   not already a submodule here (`git config -f .gitmodules --get-regexp url`) or in another
   master (rule 6).
2. **New repo:** name it `<Subject>-<Role>`, check `repo-exists`, then create it with one
   real commit (`master-repo-new`, step 2). **Existing repo:** resolve its `full_name` with
   `repo-exists`.
3. `"$GO/scripts/add-submodule.sh" <owner>/<Repo> <submodule_dir>/<role>`
   (`$GO` = `${CLAUDE_PLUGIN_ROOT}`, else the profile's `plugin_root`).
4. Add the component's row to the master README table.
5. `git add -A && git commit -m "Add <role> (<owner>/<Repo>)" && git push`.
6. **Adopted repo with a loose clone:** retire it per `master-repo-consolidate` step 3, and
   move its shortcut (if any) to the submodule path.

## Verify

`git submodule status <path>` shows a commit, `.gitmodules` has `branch =` for it, and the
master's remote has the new commit (`git ls-remote origin HEAD`).
