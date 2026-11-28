---
name: parallel-private
description: Make a private twin of a public repo, fresh single commit or full-history mirror, cloned locally. Use on "private copy of this repo", "parallel private version", "mirror this privately".
---

# Parallel private repo

## Inputs

1. **Source**: a local repo (default: the current directory) or `owner/name`.
2. **Name**: default `<source>-Private`; confirm.
3. **History**: **fresh** (default, one initial commit of the current tree) or **mirror**
   (all branches and tags).
4. **Location**: beside the source, or per profile `repos_root` / `layout`.

## Steps

1. Confirm. `repo-exists`, then `gh repo create <owner>/<name> --private`.
2. **Fresh:**

   ```bash
   mkdir -p <target>
   git -C <source> ls-files -z --cached --others --exclude-standard | rsync -a --from0 --files-from=- <source>/ <target>/
   cd <target> && git init -b main && git add -A && git commit -m "Initial import from <source>"
   git remote add origin https://github.com/<owner>/<name>.git && git push -u origin main
   ```

   **Mirror** (warn: pushes every branch and tag):

   ```bash
   tmp=$(mktemp -d) && git clone --bare <source> "$tmp/r.git"
   git -C "$tmp/r.git" push --mirror https://github.com/<owner>/<name>.git
   git clone https://github.com/<owner>/<name>.git <target> && rm -rf "$tmp"
   ```

3. Verify `gh api repos/<owner>/<name> -q .visibility` is `private`.

Report the URL, path and mode, and that pushes to the source don't reach the twin. To keep
them in step, add the source as a second remote (`git remote add upstream <url>`) and merge
from it. Never change the source repo's remotes or history.
