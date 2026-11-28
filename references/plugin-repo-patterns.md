# Plugin repo patterns

How the repositories around an agent plugin (Claude Code or any skills plugin) are laid out on
GitHub. Pick the lightest shape that fits.

| Shape | Repos | Use when |
|---|---|---|
| **Plugin only** | plugin | The subject needs no state beyond the plugin, the user's profile and the live system |
| **Plugin + companion workspace** | plugin, one workspace | One ongoing subject (a home system, an account, a product) whose state, inventory and history the plugin's skills keep |
| **Plugin + template + instances** | plugin, template, many instances | The plugin works on *many* similar projects (one per case, search, client, trip), each needing the same file structure |
| **Template only** | template, instances | A reusable file structure with no plugin behind it |

Skills: `plugin-workspace-pair` (shape 2), `template-repo-create` and `template-repo-instantiate`
(shapes 3 and 4). For the plugin's own internals (overlay folder, settings, marketplace), follow the
Public Plugin, Private Overlay standard (`danielrosehill/Public-Plugin-Private-Overlay`) or your own
plugin-authoring route (profile `notes`).

## Rules for every shape

- **Visibility.** Plugin and template public by default: they hold procedure and structure. Workspaces
  and instances private by default: they hold someone's state. No personal particulars in a plugin or a
  template, ever.
- **Cross-links.** The plugin README names the workspace or template repo; the workspace or template
  README and CLAUDE.md name the plugin. An instance records its template in its marker file.
- **Workspace pointer.** The plugin never hard-codes a workspace path. It resolves one: an env var
  `<PLUGIN>_WORKSPACE`, then the user's overlay/config (`workspace_path`), then a marker search from the
  current directory upward. No pointer and no marker: offer to create one.
- **Marker file** `.<plugin-name>` at the workspace or instance root (YAML):

  ```yaml
  created: 2026-11-28
  subject: "One line describing this workspace"
  plugin: <plugin-name>
  template: <owner>/<template-repo>    # instances only
  template_version: "1.2"              # instances only: template.json version at creation
  repo: <owner>/<name>
  ```

- **Canonical sources.** Deployment and code repos stay canonical for code and config; a workspace
  links to them, never copies. The template is canonical for shared structure; instances are not forks
  and receive template changes only through a deliberate upgrade.
- **Changing skills write back.** A plugin skill that changes something updates the workspace (the
  inventory file it touched, one dated line in `log.md`) and commits and pushes it.

## Template manifest

A template repo carries `template.json` at its root, so the plugin and the instances agree on structure:

```json
{
  "template": "acme-org/Case-Workspace-Template",
  "version": "1.2",
  "plugin": "case-manager",
  "required": ["CLAUDE.md", "inbox/", "notes/", "output/"],
  "optional": ["research/"],
  "placeholders": ["{{SUBJECT}}", "{{CREATED}}"],
  "changes": [
    {"version": "1.2", "date": "2026-11-28", "added": ["output/"], "renamed": {}, "removed": []}
  ]
}
```

The plugin's skills reference only paths listed in `required` or `optional`. A path change bumps
`version` and adds a `changes` entry; that list is what `template-repo-instantiate --upgrade` applies to
an existing instance.
