# {{Name}}: agent notes

Master repo. Each folder under `{{repos}}/` is a git submodule pointing at its own repository;
the table in README.md is the map. This file holds the rules only: facts about a component
belong in that component's own CLAUDE.md.

- Start of a session: `git submodule update --init --recursive && git submodule update --remote --merge`.
- Work inside the component folder. If HEAD is detached, `git switch <branch>` before committing.
- Commit and push inside the component first, then at this root `git add {{repos}}/<x>`,
  commit `Bump <x>` and push.
- New component: add it with `-b <branch>` and an HTTPS URL, and add a README row. Don't clone
  a component anywhere else on this machine; this is its working copy.
- Never commit build output or secrets here; this repo holds pointers, README and CLAUDE.md.
