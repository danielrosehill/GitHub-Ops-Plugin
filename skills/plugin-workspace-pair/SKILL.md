---
name: plugin-workspace-pair
description: Create an agent plugin repo plus its companion workspace repo (state, inventory, log), cross-linked, with a workspace pointer and marker. Use on "new plugin with a workspace", "plugin plus a repo for its state".
---

# Plugin + companion workspace

One plugin holds the procedures; one workspace repo holds the state they work on (what exists,
inventories, decisions, history). Read `references/plugin-repo-patterns.md` and the profile first.
If the plugin will serve many similar projects, use a template instead (`template-repo-create`).

## 1. Look before creating

Search for an existing plugin, workspace or repo on the subject (`repo-exists`, local folders under
`repos_root` and `plugins_root`, the user's catalogue or repo index per profile `notes`). Extend what
exists rather than starting a parallel pair, and say what you found.

## 2. Plan (wait for a yes)

| | Name | Visibility | Local path |
|---|---|---|---|
| Plugin | `plugin_repo_pattern` with the subject (default `{Name}-Plugin`); manifest name kebab-case | public unless it would hold private content | `plugins_root` (default `repos_root`) |
| Workspace | `{Subject}-Workspace` or the user's naming | `workspace_visibility` (default private) | narrowest group under `repos_root` |

Plus 3 to 6 plugin skills named for what the user will ask (status, add/change, troubleshoot), and the
workspace files below. Say in one line why each repo has its visibility.

## 3. Workspace repo

```
<Workspace>/
├── .<plugin-name>     # marker (references/plugin-repo-patterns.md)
├── CLAUDE.md          # what the subject is, how to reach the live system, which repos are canonical,
│                      # secret *names* only, "the <plugin> plugin holds the procedures"
├── README.md          # current state in a table, absolute dates, confirmed vs assumed
├── inventory/         # machine-facing state as JSON
└── log.md             # dated one-line changes, newest first
```

Fill it from what you verified live, not from old notes. No credential values.
Create with a real first commit (`create-repo` steps 3-4) at the workspace visibility.

## 4. Plugin repo

Scaffold the plugin with the user's plugin-authoring route (profile `notes`; otherwise the platform's
plugin layout: manifest, `skills/<name>/SKILL.md`, README, LICENSE). Add to it:

- `references/workspace.md`: how skills find the workspace (env `<PLUGIN>_WORKSPACE`, then the user's
  overlay `workspace_path`, then a marker search upward), and what to do with none (offer to create).
- In every changing skill, a last step: update the inventory file it touched, add a `log.md` line,
  commit and push the workspace.
- Read-only skills read the live system first and the workspace second, and report drift.
- No personal particulars in a public plugin: hosts, IDs and accounts live in the workspace or overlay.

Create the repo (`create-repo`), then register it wherever the user's plugins are listed (marketplace),
per their route.

## 5. Cross-link and verify

- Plugin README names the workspace repo (or, for a public plugin with a private workspace, says
  "a private workspace created from these instructions" without naming it). Workspace README and
  CLAUDE.md name the plugin.
- Save the workspace pointer in the user's overlay for this plugin.
- Verify: both repos exist with the planned visibility (`gh api repos/<r> -q .visibility`), the marker
  parses, and a read-only plugin skill finds the workspace through the pointer.

## Report

Both repo URLs and local paths, visibility and why, the skills list, where the pointer is saved.
