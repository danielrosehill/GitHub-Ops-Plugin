---
name: master-repo-sync
description: Daily routine in a master repo: pull every submodule to its branch head, commit and push inside a component, then bump the pointer in the master. Use on "sync the master repo", "update submodules", "bump the submodule".
---

# Work in a master repo

## Sync (start of every session)

```bash
git pull --ff-only
git submodule update --init --recursive
git submodule update --remote --merge
git submodule foreach --quiet 'echo "$sm_path $(git rev-parse --abbrev-ref HEAD) $(git status --porcelain | wc -l) dirty"'
```

A component on `HEAD` (detached) is normal after `update --init`; switch before committing.
Report components that are dirty or have a merge conflict instead of resolving them blind.

## Change a component

```bash
cd <submodule_dir>/<x>
git switch <branch>        # the branch in .gitmodules, if HEAD is detached
# ...edit...
git add -A && git commit -m "<message>" && git push
```

If `git switch` leaves commits made on the detached HEAD behind, bring them along with
`git switch -c tmp && git switch <branch> && git merge --ff-only tmp && git branch -d tmp`.

## Bump the master

```bash
cd <master root>
git add <submodule_dir>/<x>
git commit -m "Bump <x>"
git push
```

Bump several at once with one commit listing them. Never bump to a commit that isn't pushed
in the component: `git -C <path> branch -r --contains HEAD` must list `origin/<branch>`.

## Check for drift

```bash
git submodule status          # '+' = checked-out commit differs from the recorded pointer
git diff --submodule=log      # what a bump would record
```

Stale pointers affect nothing in production; bump when it is convenient.
