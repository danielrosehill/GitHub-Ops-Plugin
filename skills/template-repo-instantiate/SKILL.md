---
name: template-repo-instantiate
description: Create a new repo from a GitHub template, fill its placeholders, write the marker and status README; or upgrade an existing instance to a newer template layout. Use on "new X from the template", "upgrade this workspace".
---

# Instantiate (or upgrade) from a template

Read `references/plugin-repo-patterns.md` and the profile first.

## New instance

1. **Template**: the plugin's overlay key `<PLUGIN>_TEMPLATE` if set, else the named template. Confirm
   it is one: `gh api graphql -f query='{repository(owner:"<o>",name:"<t>"){isTemplate}}'`. Read its
   `template.json` (`gh api repos/<o>/<t>/contents/template.json -q .content | base64 -d`).
2. **Name**: subject plus a month stamp (`Kitchen-Renovation-2611`) so a second project on the same
   subject is a new repo, not an overwrite. `repo-exists` must miss.
3. **Confirm**, showing the exact command, that it will be private (unless asked otherwise) and what it
   will hold:

   ```bash
   gh repo create <owner>/<name> --template <o>/<t> --private --clone --description "<subject>"
   ```

   Run it from the target folder under `repos_root`. The instance gets one squashed initial commit and
   no upstream link: it is not a fork. Only the default branch is copied (`--include-all-branches` for
   more); issues, settings, topics and LFS objects are not.
4. **Settle it in:**
   - Replace every placeholder listed in `template.json`; `grep -rn '{{' .` must come back empty
     (outside files that legitimately contain braces).
   - Write the marker `.<plugin>` with `created`, `subject`, `plugin`, `template`, `template_version`
     (the manifest's `version`), `repo`.
   - Replace `README.md` with a short status page for this instance (subject, date opened, state, where
     output lands); the template README describes the template.
   - Check every `required` path exists.
   - Commit ("Set up <subject>") and push.
5. If the profile has `shortcut.command` and the user wants one, add it.

Hand off to the plugin's first working skill as a separate step.

## Upgrade an existing instance

1. Read the instance marker's `template_version` and the template's current `template.json`.
2. Collect the `changes` entries newer than the instance's version. Show the plan: folders and files to
   add, renames, removals.
3. Apply: create added paths (copy the template's version of added files only where the instance has
   none), `git mv` renames, and for removals move content to `archive/` rather than deleting, unless the
   user says delete. **Never overwrite a file the instance has changed.**
4. Set `template_version` in the marker, commit "Upgrade to template <version>", push.

To find all instances of a template:

```bash
gh repo list <owner> --limit 5000 --json nameWithOwner,templateRepository \
  -q '.[] | select(.templateRepository.name=="<t>") | .nameWithOwner'
```

`templateRepository` is set only for repos created from the template on GitHub; instances made by
copying won't show, so also search local folders for the marker file.
