---
name: configure
description: Create, show or update the github-ops profile: owners, clone folder layout, naming, master repo pattern, shortcut command, admin token route. Use on "set up github-ops", "show my github-ops settings".
---

# Configure github-ops

The profile format and lookup order are in `references/profile.md`.

## Show

`"$GO/scripts/profile-path.sh"` (`$GO` = `${CLAUDE_PLUGIN_ROOT}`, else profile `plugin_root`),
then print the file as a table of key, value and whether it is the default. Check that
`repos_root` and `groups_doc` exist, that `shortcut.command`'s program is on `PATH`, and that
`gh auth status` passes. Never print a token.

## Create or update

1. Detect what you can: `gh api user -q .login`, `gh api user/orgs -q '.[].login'`, where
   existing clones live (`git -C <dir> rev-parse` on a few likely folders), whether clones are
   flat or grouped, the naming of the user's existing repos, a shortcut tool on `PATH`
   (`zoxide`, a custom alias function), a token env var or a secrets wrapper.
2. Propose every value in one table; ask only about what you couldn't detect.
3. Write JSON to the first writable location in the lookup order (default
   `${CLAUDE_USER_DATA:-~/.claude-user-data}/github-ops/profile.json`), mode 600. If that
   folder is a git repo, commit only this file.
4. Show what was saved. The profile holds references to secrets, never values.
