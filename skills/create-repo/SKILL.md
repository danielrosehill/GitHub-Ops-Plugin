---
name: create-repo
description: Create a GitHub repo with a real first commit, named and placed per the profile (owner, folder, visibility), and verify it. Use on "create a repo", "new private repo for X".
---

# Create a GitHub repo

Hand off instead: a project with several repos → `master-repo-new`; a component of an existing
master → `master-repo-add-component`; a copy of the current code → `breakaway-repo`; a private
twin of a public repo → `parallel-private`.

## Inputs

- **Name**: per profile `repo_naming` (default Title-Case-Hyphenated).
- **Owner**: `owners.default` unless named.
- **Visibility**: `default_visibility`, but **private when it will hold private material**
  (credentials, personal or client data, private hostnames). Say which in one line.
- **Description**: one sentence.

## Steps

1. `repo-exists` first: creating over a rename redirect or a forgotten local clone is the
   failure this prevents.
2. Folder: `layout: flat` → `<repos_root>/<Name>`. `grouped` → the **narrowest** group that
   fits (read `groups_doc`, or list the folders); name it and why in one line, ask only if
   two fit equally.
3. Scaffold and commit (a commit must exist, or `--push` silently makes an empty repo):

   ```bash
   mkdir -p <dir> && cd <dir>
   git init -b main
   printf '# %s\n\n%s\n' "<Name>" "<description>" > README.md
   git add -A && git commit -m "Initial commit"
   gh repo create <owner>/<Name> --<public|private> --description "<description>" --source=. --push
   ```

   Before pushing to a public repo, check the tree holds no credentials or personal data.
4. Verify, not by exit code:

   ```bash
   gh api "repos/<owner>/<Name>" -q '{repo:.full_name, visibility:.visibility, pushed:.pushed_at}'
   git ls-remote --exit-code origin >/dev/null && echo "remote ok"
   ```

5. If `shortcut.command` is set and the user asked for a shortcut, add one.

Report the slug, visibility and local path.
