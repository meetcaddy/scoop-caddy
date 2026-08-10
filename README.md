# meetcaddy/scoop-caddy

Caddy Scoop bucket. Windows install rail for the Caddy framework set.

## Status

**Pre-release.** v0.1.0 is not yet tagged. End-to-end Windows verification
(Plan 7.5-03b) is the ship gate. Customer install instructions publish in
Plan 7.5-05 (Windows-aware plugin README rewrite) once a Windows rig is
available for validation.

The bucket exists publicly so Plan 7.5-03b can iterate quickly when that
moment arrives. **Do not use the bucket yet for production installs.**

## What this bucket bundles

| Manifest | Framework | Source | Customer surface |
|---|---|---|---|
| `caddy-base` | BASE | `@chrisai/base@3.1.5` (npm, MIT) + Caddy 3.1.5.2 patch | 15 slash commands + 1 suite anchor skill + base-mcp source |
| `caddy-carl` | CARL | `github.com/meetcaddy/carl@2.1.0` (MIT) | MCP-only: 31 `mcp__carl-mcp__*` tools (8 v2 starter set) |
| `caddy-paul` | PAUL | `github.com/meetcaddy/paul@v0.2.0` (private) | 28 slash commands + 12 specialist subagents |
| `caddy-seed` | SEED | `github.com/meetcaddy/seed@v0.1.1` (private) | 6 slash commands (pre-PAUL ideation) |
| `caddy-skillsmith` | Skillsmith | `github.com/meetcaddy/skillsmith@v0.1.0` (private) | 12 slash commands (skill authoring meta-framework) |
| `caddy-aegis` | Aegis | `github.com/meetcaddy/aegis@v0.1.0` (private) | 10 slash commands (security audit) + 4 native CLI deps |
| `caddy-frameworks` | Meta-manifest | this repo | `depends` chain + bundles `caddy-link.ps1` helper |

The `caddy-frameworks` meta-manifest is the customer entry point. Once it
ships at v0.1.0, the Windows install one-liner will be (gated on Plan 7.5-03b):

```powershell
scoop bucket add caddy https://github.com/meetcaddy/scoop-caddy
scoop install caddy-frameworks
caddy-link
```

That installs all 6 frameworks + 4 of Aegis's 5 CLI deps + creates junctions
from `%USERPROFILE%\.claude\` to the Scoop install paths.

## Architecture mirror: this bucket mirrors `meetcaddy/homebrew-caddy` v0.3.0

Same SHA pins. Same install layouts (Cellar-equivalent `share/caddy-<name>/`
under each Scoop install dir). Same `caddy-link` UX (junctions instead of
symlinks; same `+` / `=` / `!` / `i` stdout symbols).

| Aspect | Mac (Homebrew tap) | Windows (this bucket) |
|---|---|---|
| Tap/bucket repo | `meetcaddy/homebrew-caddy` | `meetcaddy/scoop-caddy` |
| Install command | `brew tap meetcaddy/caddy && brew install caddy-frameworks` | `scoop bucket add caddy ... && scoop install caddy-frameworks` |
| Link helper | `bin/caddy-link` (bash) | `bin/caddy-link.ps1` (PowerShell) |
| Link mechanism | Symlinks (`ln -sfn`) | Junctions (`New-Item -ItemType Junction`) |
| Target dir | `~/.claude/` | `%USERPROFILE%\.claude\` |
| npm tarball auth | Public | Public |
| Private repo auth | git CLI (`using: :git`) | git CLI (`installer.script` runs `git clone`) |
| Aegis CLI deps | 5 of 5 (Homebrew) | 4 of 5 (Scoop main); semgrep needs WSL |

## Customer prerequisites (when v0.1.0 ships)

1. **Windows 10/11** (any modern build)
2. **Scoop installed**: see https://scoop.sh
3. **Git CLI authenticated** to GitHub: `gh auth login` (or git credential
   manager with a token that has `repo` scope)
4. **Collaborator access** to the 4 private framework repos under
   `meetcaddy/*` (provisioned during Caddy customer onboarding)
5. **Node.js** (auto-installed by `caddy-base` + `caddy-carl` manifests via
   `depends`)
6. **Optional: WSL** if customer wants semgrep coverage in Aegis

## Bucket structure

```
scoop-caddy/
  README.md              this file
  LICENSE                MIT
  .gitignore
  bucket/                Scoop manifests
    caddy-base.json
    caddy-carl.json
    caddy-paul.json
    caddy-seed.json
    caddy-skillsmith.json
    caddy-aegis.json
    caddy-frameworks.json
  bin/
    caddy-link.ps1       PowerShell junction helper
```

## License

The Scoop manifests and `caddy-link.ps1` in this repository are MIT-licensed
(see LICENSE). The frameworks installed BY these manifests carry their own
licenses. BASE and CARL are MIT upstream from npm. PAUL, SEED, Skillsmith,
and Aegis are operator-owned proprietary; customers receive access via
GitHub collaborator add.

## Maintainer

Meet Caddy (Orbital Access LLC d/b/a Meet Caddy). https://meetcaddy.com
