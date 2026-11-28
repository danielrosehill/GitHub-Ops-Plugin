---
name: list-repos
description: List an owner's GitHub repos without silent truncation: paginate fully and reconcile the count with the API's own total. Use on "list my repos", "how many private repos".
---

# List repos for an owner

`gh repo list` defaults to 30 results and truncates without warning or a non-zero exit.

## Inputs

- **Owner**: profile `owners.default` unless named.
- **Filter**: visibility, archived, language, pushed-since (applied after the full pull).

## Steps

1. Authoritative total first:

   ```bash
   gh api user -q '.public_repos + (.total_private_repos // 0)'      # your own account
   gh api "orgs/<org>" -q '.public_repos + (.total_private_repos // 0)'   # an org
   gh api "users/<other>" -q .public_repos                              # someone else: public only
   ```

   `total_private_repos` can be `null` for some tokens; then only the public count can be
   reconciled. Say so.

2. Pull with a limit well above the total:

   ```bash
   gh repo list <owner> --limit 5000 --json name,visibility,isArchived,pushedAt,description
   ```

3. **Reconcile.** Rows ≠ total, or exactly 30 / 100 / 1000 rows: the pull was capped. Raise
   the limit and repeat. Say that the counts matched.

4. Filter afterwards, e.g. `-q '[.[] | select(.visibility=="PRIVATE" and .isArchived==false)]'`.
   `gh repo list` reports visibility in upper case.

## Output

`<n> repos for <owner> (reconciled with API total <n>)`, then the rows asked for. Archived
repos are included by default; filter them when the user means repos still in use. Read-only.
