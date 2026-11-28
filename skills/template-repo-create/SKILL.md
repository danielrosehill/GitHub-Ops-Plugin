---
name: template-repo-create
description: Create a GitHub template repository (or convert a repo into one) that provides the file structure a plugin's skills expect, with a template.json manifest and versioned layout. Use on "make a template repo for this plugin".
---

# Create a template repository

A template gives every new project the same structure, so a plugin's skills can rely on paths.
Read `references/plugin-repo-patterns.md` (template manifest, marker) and the profile first.

## 1. Decide the structure

- List every path the plugin's skills read or write. Those are `required`; nice-to-haves are
  `optional`. A skill must never reference a path that is in neither.
- Source: a new layout, or an existing, working instance to generalise (strip its content, keep the
  skeleton).
- Name: `{Subject}-Template` or the user's naming; public unless the structure itself is private.

## 2. Build it

```
<Template>/
├── template.json      # manifest: template, version, plugin, required, optional, placeholders, changes
├── README.md          # what the template is, the plugin that uses it, how to instantiate
├── CLAUDE.md          # agent rules for an *instance* (written for the instance, with {{SUBJECT}})
├── .gitignore
└── <dirs>/.gitkeep    # git drops empty folders; every required folder needs a .gitkeep
```

- **Usable standalone**: someone without the plugin can instantiate it and understand it from the README.
- **Placeholders** use `{{UPPER_SNAKE}}` and are listed in `template.json` so instantiation can check none
  survive. No real names, hosts or IDs: a template is copied verbatim into every instance.
- Start `version` at `"1.0"` with one `changes` entry.

## 3. Publish as a template

```bash
gh repo create <owner>/<Template> --public --description "<one line>" --source=. --push
gh repo edit <owner>/<Template> --template
gh api graphql -f query='{repository(owner:"<owner>",name:"<Template>"){isTemplate}}'   # expect true
```

Converting an existing repo: check its history first (`set-repo-visibility` step 2) if it is going
public; template instances start from the current tree, but the template repo itself exposes its history.

## 4. Wire the plugin to it

- The plugin's instantiate skill takes the template from the user's overlay key `<PLUGIN>_TEMPLATE`,
  defaulting to `<owner>/<Template>`, so a fork of the template wins.
- Skills read paths from the instance's layout as listed in `template.json`, and check the instance's
  marker `template_version` before relying on a path added later.
- Plugin README and template README name each other.

## 5. Changing the template later

Edit the template, bump `version`, add a `changes` entry (`added`, `renamed`, `removed`), push. Existing
instances don't change on their own: upgrade each deliberately with `template-repo-instantiate` (upgrade
mode). Bump the plugin too if its skills now use the new paths.

## Report

Template URL, `isTemplate: true` confirmed, the required/optional path list, and which plugin points at it.
