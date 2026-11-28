# GitHub Ops: maintainer notes

- Release tier: **small** (`v1.0`, `v1.1`, …). `plugin.json` `version` `1.N.0` = release `v1.N`; keep the marketplace entry in step.
- **No personal details in this repo**: no real account or org names other than the author credit and repo URL, no home paths, hostnames, secret-manager names or private repo names. Examples use `alex-dev`, `acme-org`, `Acme-*`. Per-user values belong in the profile (`references/profile.md`), never in a skill.
- Shared procedure lives in `references/` (profile, auth, master-repo shape); skills point to it rather than repeating it.
- Scripts in `scripts/` are plain bash plus `gh`; skills call them as `$GO/scripts/...` where `$GO` is `${CLAUDE_PLUGIN_ROOT}` or the profile's `plugin_root`.
- Every write skill follows: resolve canonical names → plan → explicit confirmation of the exact list → apply → verify from the API.
- `parallel-private` is named "private" but is public content: `.gitignore` re-includes it because a global `**/*private*/` ignore rule dropped it from v1.0 on 2026-11-28. Check `git ls-files skills | grep -c SKILL.md` matches `ls skills | wc -l` before a release.
