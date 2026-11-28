# {{Name}}

{{One-sentence description of the project.}}

Master repo for {{Subject}}: each component is its own repository, included here as a git
submodule. This repo deploys nothing.

| Component | Path | Repository | Branch | Deploys to |
|---|---|---|---|---|
| {{Android app}} | `{{repos/android}}` | [{{owner/Subject-Android}}](https://github.com/{{owner/Subject-Android}}) | `main` | {{Play Store / none}} |
| {{Website}} | `{{repos/website}}` | [{{owner/Subject-Website}}](https://github.com/{{owner/Subject-Website}}) | `main` | {{host / domain}} |

## Get started

```bash
git clone --recurse-submodules https://github.com/{{owner}}/{{Name}}.git
cd {{Name}}
git submodule update --remote --merge   # bring every component to its branch head
```

Change a component inside its folder and push there, then commit the updated pointer here
("Bump <component>").
