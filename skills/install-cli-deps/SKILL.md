---
name: install-cli-deps
description: Install or update multi-gitter and git-xargs (CLIs the github-ops bulk skills use) from checksummed release binaries. No compiling.
---

# Install github-ops CLI dependencies

Installs or updates the third-party CLIs that `bulk-apply-change` uses, from prebuilt GitHub
release binaries. Nothing is compiled. `gh`, `git` and `jq` are checked but not installed:
they come from the system package manager.

| Tool | Repo | Used by |
|------|------|---------|
| `multi-gitter` | lindell/multi-gitter | `bulk-apply-change` (default engine) |
| `git-xargs` | gruntwork-io/git-xargs | `bulk-apply-change` (alternative engine) |

## Steps

1. Report what is installed and what is latest, changing nothing:
   ```bash
   GO="${CLAUDE_PLUGIN_ROOT:-<plugin_root from the profile>}"
   "$GO/scripts/install-cli-deps.sh" --check
   ```
2. If anything shows `needs-install` or `missing`, show the table and install on a yes:
   ```bash
   "$GO/scripts/install-cli-deps.sh"                 # both tools, into ~/.local/bin
   "$GO/scripts/install-cli-deps.sh" multi-gitter    # one tool
   "$GO/scripts/install-cli-deps.sh" --dir /usr/local/bin   # needs write access there
   ```
3. Confirm with `multi-gitter version` and `git-xargs --version`, and that the install
   directory is on `PATH`.

## Notes

- Output is one JSON line per tool (`status`: `present`, `missing`, `up-to-date`,
  `needs-install`, `installed`).
- The script picks the newest non-prerelease release **that has a binary for this platform**:
  some releases ship with no assets (git-xargs v0.1.17, 2026-11-11), so "latest" can be one
  release behind the tag list. That is expected.
- Each download is verified against the release's checksum file (`checksums.txt` /
  `SHA256SUMS`); a mismatch aborts the install.
- Platforms: Linux and macOS, x86_64 and arm64. Network calls: GitHub API and release downloads.
