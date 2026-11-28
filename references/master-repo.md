# The master repo shape

A master repo gathers one project's repos (an Android app, a website, a backend, docs, the
project's agent plugin) as **git submodules** in one place. Each component stays an atomic
repo with its own history, CI and deployment; the master deploys nothing. Work starts in the
master, and the submodules are the only working copies of the components, so no standalone
clone drifts.

```
<Subject>-Hub/                 # name from profile master_repo.name_pattern
├── README.md                  # the map: component, path, repo, branch, deploy target
├── CLAUDE.md                  # the rules below, for agents
├── .gitmodules                # every entry has branch = <branch>
└── repos/                     # profile master_repo.submodule_dir
    ├── android/               # -> owner/Subject-Android
    ├── website/               # -> owner/Subject-Website
    └── ...
```

## Rules

1. **Pin the branch.** Add every submodule with `-b <branch>` (the component's default branch,
   `main` or `master`). Without it, `git submodule update --remote` tracks the wrong branch.
   `scripts/add-submodule.sh` reads the default branch from the API and does this.
2. **HTTPS URLs** (`https://github.com/<owner>/<repo>.git`) in `.gitmodules`, so the master
   clones anywhere. Push access is a credential-helper matter, not a URL one.
3. **Short lowercase submodule paths** by role (`android`, `website`, `api`), not the repo name.
4. **The map, not the facts.** The master's README and CLAUDE.md say what is where. Facts about
   a component live in that component's own README/CLAUDE.md, or they drift.
5. **One component, one submodule.** Several sites served from one repo are one submodule.
6. **Nothing nested twice.** A component is a submodule of one master only.
7. **Pointers go stale between bumps.** The master records a commit per component; that lags
   the component's branch until someone bumps it. Nothing in production depends on it.

## Working in it (also in the master's CLAUDE.md)

- Clone: `git clone --recurse-submodules <url>`; existing clone: `git submodule update --init --recursive`.
- Sync: `git submodule update --remote --merge`.
- Change a component: `cd repos/<x>`, `git switch <branch>` if HEAD is detached, commit, push there.
- Then bump: at the root, `git add repos/<x>`, commit `Bump <x>`, push.
- Moving the master folder with `mv` is safe: submodule paths are relative.

Templates: `templates/master-repo/README.md` and `templates/master-repo/CLAUDE.md`.
