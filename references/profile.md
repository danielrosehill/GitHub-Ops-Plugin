# The github-ops profile

Every value that differs between users lives in one JSON file, never in the skills.

## Where it is (first match wins)

1. `$GITHUB_OPS_PROFILE`: path to the file itself
2. `$CLAUDE_USER_DATA/github-ops/profile.json`
3. `~/.claude-user-data/github-ops/profile.json`
4. `${XDG_CONFIG_HOME:-~/.config}/github-ops/profile.json`

`scripts/profile-path.sh` prints the path it resolved (exit 1 if none). For hosted clients
with no local files, the same JSON can live in a memory or context record named
`github-ops profile`.

**No profile:** ask only for what the task needs (usually the owner and where to clone),
do the task, then offer to save the answers with `configure`.

## Format

```json
{
  "owners": {
    "default": "alex-dev",
    "others": ["Acme-Labs"]
  },
  "repos_root": "~/code",
  "layout": "grouped",
  "groups_doc": "~/code/README.md",
  "repo_naming": "Title-Case words joined by hyphens; keep acronyms and brand caps (GitHub, API)",
  "default_visibility": "public",
  "master_repo": {
    "name_pattern": "{Subject}-Hub",
    "visibility": "private",
    "submodule_dir": "repos",
    "examples": ["Acme-Website-Hub"]
  },
  "shortcut": {
    "command": "zoxide add {path}",
    "name_style": "short lowercase word, no hyphens",
    "list_command": null
  },
  "admin_token": {
    "env": "GH_ADMIN_TOKEN",
    "command": null,
    "op_ref": null
  },
  "plugins_root": "~/code/plugins",
  "plugin_repo_pattern": "{Name}-Plugin",
  "workspace_visibility": "private",
  "plugin_root": "~/src/GitHub-Ops-Plugin",
  "notes": []
}
```

| Key | Meaning | Default when absent |
|---|---|---|
| `owners.default` | Account or org new repos go under | the `gh` login (`gh api user -q .login`) |
| `owners.others` | Further owners to check in `repo-exists` and list in `list-repos` | none |
| `repos_root` | Where clones live | ask |
| `layout` | `flat` (`<root>/<Repo>`) or `grouped` (`<root>/<group>/<Repo>`) | `flat` |
| `groups_doc` | For `grouped`: a file listing the groups, read to pick one | list the folders under `repos_root` |
| `repo_naming` | Naming rule for new repos, in words | Title-Case-Hyphenated |
| `default_visibility` | `public` or `private` for `create-repo` | `public` |
| `master_repo.name_pattern` | Name for a master repo; `{Subject}` is the project name | `{Subject}-Hub` |
| `master_repo.visibility` | Master repo visibility | `private` |
| `master_repo.submodule_dir` | Folder inside the master that holds the submodules | `repos` |
| `master_repo.examples` | Existing master repos, used as references for shape | none |
| `shortcut.command` | Command that gives a folder a jump name; `{name}` and `{path}` are filled in. `null` = no shortcuts | `null` |
| `shortcut.name_style` | How to pick shortcut names | short lowercase |
| `shortcut.list_command` | Command that lists existing shortcuts (to avoid collisions) | none |
| `admin_token.env` | Env var holding a token with `delete_repo` / admin scope | `GH_ADMIN_TOKEN` |
| `admin_token.command` | Command that prints that token, e.g. a secrets-manager wrapper | none |
| `admin_token.op_ref` | 1Password reference (`op://vault/item/field`), read with `op read` | none |
| `plugins_root` | Where plugin repos are cloned (`plugin-workspace-pair`) | `repos_root` |
| `plugin_repo_pattern` | Repo name for a plugin; `{Name}` is the subject | `{Name}-Plugin` |
| `workspace_visibility` | Visibility of companion workspaces and template instances | `private` |
| `plugin_root` | Path to a clone of this plugin, for runtimes that serve skills without `${CLAUDE_PLUGIN_ROOT}` (scripts are run from here) | `${CLAUDE_PLUGIN_ROOT}` |
| `notes` | Free text the skills should honour: routes to the user's other tools, local exceptions | none |

The profile holds references to secrets, never secret values.
