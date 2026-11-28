---
name: set-repo-visibility
description: Flip a GitHub repo between public and private, sweeping history for secrets before anything private is published. Use on "make X public", "make this repo private".
---

# Change a repo's visibility

Needs only `repo` scope. For one repo; for many, `bulk-repo-ops`.

1. Read the current state (`repo-visibility`). Already the target: say so and stop.

2. **Private → public: sweep first, then ask.** Every commit in history becomes public, not
   just the current tree; a file deleted later is still served from history.

   ```bash
   gh api "repos/<owner>/<name>/secret-scanning/alerts" -q 'length' 2>/dev/null
   git -C <clone> log --all --name-only --pretty=format: | sort -u | grep -Ei \
     '(\.env|\.pem|\.key|credential|token|secret|id_rsa|\.p12|\.keystore)' || echo "no credential-shaped paths in history"
   git -C <clone> log --all --format='%ae' | sort -u        # author emails that will be published
   ```

   If the user keeps a list of personal terms, grep `git log -p --all` for them too. Report
   what the sweep found, then ask for confirmation quoting the slug. If history holds
   something private, don't flip: recreate a clean public repo instead.

3. **Public → private:** no sweep, but say first: forks stay public with their copy, stars and
   watchers are lost, inbound links and Pages sites start failing (free plans disable Pages
   on private repos).

4. Apply:

   ```bash
   gh repo edit <owner>/<name> --visibility <public|private> --accept-visibility-change-consequences
   ```

   The flag is mandatory on recent `gh`; without it the command waits on a prompt.

5. Verify from the API: `gh api "repos/<owner>/<name>" -q .visibility`.

6. Name any marketplace, index or site that lists the repo and now needs updating; don't edit
   those here. Making a repo public reaches an audience and can't truly be undone.
