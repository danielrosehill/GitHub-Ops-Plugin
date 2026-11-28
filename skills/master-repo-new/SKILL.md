---
name: master-repo-new
description: Start a new project as a master repo plus its component repos (app, website, API...), each created and wired in as a submodule from day one. Use on "new project with a master repo", "create X with repos for the app and site".
---

# New project: master repo first

For a project that doesn't exist yet. Creates the master repo and every component repo
together, so the submodule structure holds from the first commit. For repos that already
exist, use `master-repo-consolidate`; to add one component later, `master-repo-add-component`.

Read `references/master-repo.md` (the shape and rules) and the profile
(`references/profile.md`) first.

## 1. Plan (one message, then wait for a yes)

From the request, work out:

- **Subject**: the project name, in the profile's `repo_naming` style.
- **Master repo name**: `master_repo.name_pattern` with `{Subject}` filled in; visibility
  `master_repo.visibility`.
- **Components**: one row each with role, repo name (`<Subject>-<Role>`, e.g. `Acme-Android`,
  `Acme-Website`), visibility (`default_visibility` unless the content is private) and the
  submodule path (`<submodule_dir>/<role>`, lowercase).
- **Owner**: `owners.default` unless the user names another.
- **Local path**: under `repos_root`; for `layout: grouped`, pick the narrowest group from
  `groups_doc` and say why in one line.
- **Shortcut name**, if `shortcut.command` is set: one for the master (components are reached
  through it). Check it is free with `shortcut.list_command`.

Run `repo-exists` on every name. An existing one is not a new component: offer to adopt it
instead (that path is `master-repo-add-component`).

Show the plan as a table. Repo creation publishes public repos: the yes covers the table
as shown, nothing added afterwards.

## 2. Create the components

For each component, a repo with one real commit (a submodule can't point at an empty repo):

```bash
tmp=$(mktemp -d) && cd "$tmp"
git init -b main
printf '# %s\n\n%s\n\nPart of [%s](https://github.com/%s/%s).\n' \
  "<Repo>" "<one-line description>" "<Master>" "<owner>" "<Master>" > README.md
git add -A && git commit -m "Initial commit"
gh repo create <owner>/<Repo> --<visibility> --description "<description>" --source=. --push
cd - && rm -rf "$tmp"
```

Seed from a template if the component type has one the user uses (an Android or site
starter): `gh repo create --template <tmpl>`, then check it has a commit.

There is no standalone clone of a component: the submodule is its working copy.

## 3. Create the master

```bash
mkdir -p <local-path>/<Master> && cd <local-path>/<Master>
git init -b main
"$GO/scripts/add-submodule.sh" <owner>/<Repo> <submodule_dir>/<role>    # once per component
```

`$GO` is `${CLAUDE_PLUGIN_ROOT}`, else the profile's `plugin_root`. The script pins the
branch and prints a JSON line per component; keep them for the README.

Write `README.md` and `CLAUDE.md` from `templates/master-repo/`, filling every `{{...}}`.
No placeholder may survive (`grep -n '{{' README.md CLAUDE.md` must be empty).

```bash
git add -A && git commit -m "Create <Master> with <n> components"
gh repo create <owner>/<Master> --<master visibility> --description "<description>" --source=. --push
```

## 4. Shortcut

If `shortcut.command` is set, run it with `{name}` and `{path}` filled for the master.

## 5. Verify

- `git clone --recurse-submodules` the master into a temp dir: every component folder is
  populated, and for each, `git -C <component> branch -r --contains HEAD` lists
  `origin/<branch>` (HEAD is detached after a submodule update; that is normal). Delete the
  temp clone.
- `gh api repos/<owner>/<each>` returns the expected `visibility`.
- `.gitmodules` has a `branch =` line for every entry.

## Report

Master repo URL and local path, a table of components (repo, path, branch, visibility), the
shortcut, and the one-line daily routine: `git submodule update --remote --merge`, then work
inside a component (`master-repo-sync`).
