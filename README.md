# GitHub Ops

Agent skills for GitHub repository work: **master repos** that hold a project's atomic repos
as submodules, **bulk operations** across many repos, and safe **primitives** (exists, list,
visibility, create, delete, breakaway, private twin) that check the real state instead of
trusting exit codes.

## Master repos

You keep one repo per thing: the Android app, the website, the API, the docs. At some point
the project needs one place to start from. A master repo holds each component as a
branch-pinned git submodule; every component keeps its own history, CI and deployment.
Shape and rules: [`references/master-repo.md`](references/master-repo.md).

| Skill | Use |
|---|---|
| `master-repo-new` | New project: create the master repo and every component repo together, wired as submodules from the first commit |
| `master-repo-consolidate` | Existing repos: gather them under a master, retire the loose clones safely (unpushed work, ignored files, live sessions), repoint shortcuts |
| `master-repo-add-component` | Add one component, created new or adopted |
| `master-repo-sync` | Daily routine: sync all submodules, commit inside a component, bump the pointer |

## Plugins, workspaces and templates

For agent plugins and the repos around them. Shapes and rules (visibility, cross-links, workspace
pointer, marker file, `template.json` manifest): [`references/plugin-repo-patterns.md`](references/plugin-repo-patterns.md).

| Skill | Use |
|---|---|
| `plugin-workspace-pair` | A plugin repo plus its companion workspace repo (state, inventory, log), cross-linked |
| `template-repo-create` | A GitHub template repo with the file structure a plugin's skills expect, with a versioned manifest |
| `template-repo-instantiate` | New repo from a template (placeholders, marker, status README), or upgrade an instance to a newer layout |

## Bulk operations

Typical chain: `bulk-search` or `bulk-audit` builds the repo list → `bulk-apply-change` / `bulk-repo-ops` / `bulk-prs` changes it → `bulk-ci-status` confirms the deploys.

| Skill | Use |
|---|---|
| `bulk-repo-ops` | One GitHub-side change across many repos (topics, descriptions, visibility, archive, rename, default branch, settings, transfer): dry-run table, one confirmation, per-repo verification |
| `bulk-git-ops` | Status scan, `pull --ff-only` and push across a folder of clones |
| `bulk-apply-change` | The same file change across many repos via `multi-gitter`: script, one-repo test, dry run, direct push or PRs, API verification |
| `bulk-search` | Which repos contain a file, string, dependency or config: code search, with a local grep fallback; outputs a repo list the write skills take |
| `bulk-audit` | Read-only hygiene report (description, topics, homepage, README, license, default branch, stale) as a table plus per-finding repo lists |
| `bulk-ci-status` | Latest Actions run, Pages build and commit statuses (Vercel/Netlify/Cloudflare) per repo, failures first; optional re-run |
| `bulk-prs` | List, merge, close or comment on PRs across repos (Dependabot, bulk-change PRs); people's PRs are never bulk-merged |
| `bulk-secrets-vars` | Set, rotate or delete an Actions secret or variable across repos (or once at org level), value from a secret manager via stdin |
| `bulk-labels-rules` | Sync labels, rulesets and issue/PR templates from a source repo or spec |
| `install-cli-deps` | Install or update `multi-gitter` and `git-xargs` from checksummed release binaries (`scripts/install-cli-deps.sh`) |

## Primitives

| Skill | Use |
|---|---|
| `repo-exists` | Exact-name lookup across owners, resolving rename redirects |
| `list-repos` | Full listing reconciled with the API total (no silent 30-row cap) |
| `repo-visibility` / `set-repo-visibility` | Read visibility live; flip it, with a history sweep before going public |
| `create-repo` | New repo with a real first commit, placed per your layout |
| `delete-repo` | REST delete with an admin token: resolve renames, confirm the exact list, verify 404 |
| `breakaway-repo` | New repo seeded from the current tree, no shared history |
| `parallel-private` | Private twin of a public repo, fresh or mirrored |
| `configure` | Create or show your profile |

## Requirements

`git`, [`gh`](https://cli.github.com/) (logged in with `repo` and `read:org`), `jq`,
`python3`, `rsync`. For deletes and transfers: a token with admin rights
([`references/auth.md`](references/auth.md)); optionally the 1Password CLI `op`.

## Setup

Everything personal (owners, where clones live, naming, master-repo naming, a shortcut
command such as `zoxide add {path}`, how to get the admin token) goes in one JSON profile
outside the plugin: [`references/profile.md`](references/profile.md). Run the `configure`
skill to create it. Without one, skills ask for the few values they need.

## Installation

```bash
claude plugins marketplace add danielrosehill/Claude-Code-Plugins
claude plugins install github-ops@danielrosehill
```

## History

v1.0 released 2026-11-28; v1.1 (same day) added the plugin, workspace and template skills; v1.2 (2026-11-29) added `bulk-apply-change` and `install-cli-deps`; v1.3 (2026-12-02) added `bulk-search`, `bulk-audit`, `bulk-ci-status`, `bulk-prs`, `bulk-secrets-vars` and `bulk-labels-rules`. The primitives and the consolidation procedure were first written in
the author's private repo-management plugin and are published here in generic form;
`master-repo-new`, `master-repo-add-component`, `master-repo-sync` and `bulk-repo-ops` are new.

## License

MIT
