---
name: bulk-labels-rules
description: Sync issue labels, rulesets / branch protection, and issue or PR templates across many repos from one source repo or spec. Use on "same labels on all my repos", "protect main everywhere", "copy this ruleset to these repos", "standardise issue templates".
---

# Labels, rulesets and templates across repos

One source of truth (a repo or a JSON spec), applied to a set of repos with
plan → one yes → apply → verify.

## Labels

Source: a repo (`gh label list -R <src> --json name,color,description --limit 500`) or a
JSON spec of the same shape.

- Plan per target: labels to add, to update (colour/description differ), and extra labels the
  target has that the source lacks (report; delete only if the user asks: deleting a label
  strips it from every issue).
- Apply, simple case: `gh label clone <src> -R <target> --force` (adds and overwrites, never
  deletes). From a spec: `gh label create "<name>" -R <t> --color <hex> --description "<d>" --force`.
- Delete on request: `gh label delete "<name>" -R <t> --yes`.
- Verify: re-list and diff against the source.

## Rulesets and branch protection

Prefer rulesets over classic branch protection. Read the source:

```bash
gh api repos/<src>/rulesets -q '.[]|{id,name,target,enforcement}'
gh api repos/<src>/rulesets/<id> | jq 'del(.id,.source,.source_type,.node_id,._links,.created_at,.updated_at,.current_user_can_bypass)' > /tmp/<task>/ruleset.json
```

- Plan per target: has a ruleset of that name? identical? (`gh api repos/<t>/rulesets`).
- Create: `gh api -X POST repos/<t>/rulesets --input /tmp/<task>/ruleset.json`.
  Update: `gh api -X PUT repos/<t>/rulesets/<id> --input ...`.
- Rulesets and protection on **private** repos need a paid plan on personal accounts; a `403`
  or "Upgrade to GitHub Pro" there is that, not a bug: list those repos and move on.
- A ruleset can block the user's own direct pushes and every bulk skill that pushes to the
  default branch (`bulk-apply-change --skip-pr`). Say so in the plan and add the owner as a
  bypass actor if they push directly.
- Verify: re-read each target's ruleset and compare to the source JSON.

Classic protection instead (only if asked): `gh api -X PUT repos/<t>/branches/<b>/protection --input <json>`.

## Issue and PR templates

These are files (`.github/ISSUE_TEMPLATE/*`, `.github/pull_request_template.md`): copy them
with `bulk-apply-change` (script: copy from a source dir, idempotent). An owner-wide default
can live once in the owner's `.github` repo instead of every repo: suggest that when the set
is "all my repos".

## Report

Per repo and per item: `added / updated / unchanged / failed (reason)`; lead with the counts.
