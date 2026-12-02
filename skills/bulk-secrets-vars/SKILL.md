---
name: bulk-secrets-vars
description: Set, rotate, list or delete a GitHub Actions secret or variable across many repos (or once at org level), value read from a secret manager, never echoed. Use on "add this API key to all my site repos", "rotate the deploy token everywhere", "which repos have secret X".
---

# Actions secrets and variables across repos

Secrets are write-only on GitHub: you can see a secret's name and `updatedAt`, never its value.
Variables are readable.

## 1. Where the value comes from

Never ask the user to paste a secret into the chat and never put it on a command line or in
a file in a repo. Read it into a shell variable from the user's secret manager, in the
order the profile `notes` give, e.g.:

```bash
V=$(op read 'op://<vault>/<item>/<field>')       # 1Password
V=$(<secret-manager command>)                     # whatever the profile names
```

If there is no route, ask the user where the value lives (not what it is).

## 2. Repo-level or org-level

For repos in an **organisation**, one org secret scoped to the selected repos beats N copies:
`printf %s "$V" | gh secret set NAME --org <org> --repos a,b,c` (or `--visibility all`).
Personal accounts have no org secrets: set it per repo. Environment-scoped: add `--env <env>`.

## 3. Plan

Repo set as in `bulk-repo-ops` §1 (or `bulk-search` for "repos whose workflows use
`secrets.NAME`": `gh search code 'secrets.NAME' --owner <o> path:.github/workflows`).
Read current state, 8 at a time:

```bash
gh secret list -R <r> --json name,updatedAt -q '.[]|select(.name=="NAME")'
gh variable get NAME -R <r> 2>/dev/null
```

Table: repo, exists (and `updatedAt`), action (create / rotate / delete / skip). One yes.

## 4. Apply

```bash
printf %s "$V" | gh secret set NAME -R <r>        # value via stdin, never --body for secrets
gh variable set NAME -R <r> --body "<value>"      # variables: plain values are fine
gh secret delete NAME -R <r>   /   gh variable delete NAME -R <r>
```

`unset V` when done.

## 5. Verify

Secrets: `gh secret list -R <r>` shows `NAME` with an `updatedAt` after the run start (that is
the only evidence available; say so). Variables: `gh variable get NAME -R <r>` equals the
intended value. A rotated deploy secret is proven only by a green run that uses it: offer
`bulk-ci-status`, or `gh workflow run` on one repo first. Report
`n set / n unchanged / n failed`.
