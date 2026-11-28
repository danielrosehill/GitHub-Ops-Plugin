---
name: breakaway-repo
description: Start a new GitHub repo seeded from the current working directory (respecting .gitignore, no shared history) to try a radically different approach safely. Use on "break away from this repo".
---

# Breakaway repo

## Inputs

1. **Name**: default `<current-dir-name>-Breakaway`; confirm.
2. **Visibility**: the source repo's visibility unless told otherwise.
3. **Location**: beside the source repo, or per profile `repos_root` / `layout`.
4. **Description**: optional.

## Steps

1. Confirm the inputs.
2. `repo-exists` on the name, then `gh repo create <owner>/<name> --<visibility> [--description "..."]`
   (no `--source`).
3. Copy the tree without history, honouring `.gitignore`:

   ```bash
   mkdir -p <target>
   git ls-files -z --cached --others --exclude-standard | rsync -a --from0 --files-from=- ./ <target>/
   ```

   Not a git repo: `rsync -a --exclude=.git ./ <target>/`, then drop anything a `.gitignore`
   names.
4. Before the first push, show `git -C <target> status --short | wc -l` and a scan for
   credential-shaped files (`.env*`, `*.pem`, `*.key`); for a public target, wait for a yes.

   ```bash
   cd <target> && git init -b main && git add -A
   git commit -m "Initial breakaway from <source>"
   git remote add origin https://github.com/<owner>/<name>.git && git push -u origin main
   ```

Report the URL and path, and that the new repo shares no history with the source. Never touch
the source repo's history or remotes.
