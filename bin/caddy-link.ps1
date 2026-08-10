#Requires -Version 5.1
<#
.SYNOPSIS
  caddy-link: create junctions from %USERPROFILE%\.claude\ to installed
  Caddy framework files in Scoop install paths. Idempotent.

.DESCRIPTION
  Windows equivalent of the Homebrew tap's caddy-link bash helper.
  Run from PowerShell after `scoop install caddy-frameworks`.

  Creates junctions (not symbolic links) so it works without
  administrator privileges. Skips frameworks that aren't installed
  via Scoop. Fails fast on collisions with real directories that
  aren't already junctions.

.NOTES
  Ships with the caddy-frameworks meta-manifest.
#>

$ErrorActionPreference = 'Stop'

$claudeDir   = Join-Path $env:USERPROFILE '.claude'
$commandsDir = Join-Path $claudeDir 'commands'
$skillsDir   = Join-Path $claudeDir 'skills'

New-Item -ItemType Directory -Path $commandsDir -Force | Out-Null
New-Item -ItemType Directory -Path $skillsDir   -Force | Out-Null

function Test-IsJunction {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $false }
    return ($item.LinkType -eq 'Junction')
}

function Link-One {
    param(
        [string]$Label,
        [string]$Target,
        [string]$Source
    )

    if (-not (Test-Path -LiteralPath $Source)) {
        Write-Host "  - $Label`: source not installed, skipping"
        return
    }

    if (Test-Path -LiteralPath $Target) {
        if (Test-IsJunction -Path $Target) {
            Write-Host "  = $Label`: $Target already a junction"
            return
        }
        Write-Host "  ! $Label`: $Target exists and is not a junction"
        Write-Host "    Move it aside first: Move-Item `"$Target`" `"$Target.bak`""
        exit 1
    }

    $parent = Split-Path -Parent $Target
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    New-Item -ItemType Junction -Path $Target -Value $Source -Force | Out-Null
    Write-Host "  + $Label`: $Target -> $Source"
}

function Get-ScoopPrefix {
    param([string]$App)
    try {
        $out = & scoop prefix $App 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) {
            return $out.Trim()
        }
    } catch { }
    return $null
}

Write-Host "==> Linking Caddy frameworks into $claudeDir"

# BASE: 15 commands + suite anchor skill + framework
$basePkg = Get-ScoopPrefix 'caddy-base'
if ($basePkg) {
    Link-One 'BASE commands'  (Join-Path $commandsDir 'base')          (Join-Path $basePkg 'share\caddy-base\commands')
    Link-One 'BASE skill'     (Join-Path $skillsDir   'base')          (Join-Path $basePkg 'share\caddy-base\skill')
    Link-One 'BASE framework' (Join-Path $claudeDir   'base-framework') (Join-Path $basePkg 'share\caddy-base\framework')
}

# CARL: MCP-only (no junctions); inform customer
$carlPkg = Get-ScoopPrefix 'caddy-carl'
if ($carlPkg) {
    $carlMcp = Join-Path $carlPkg 'share\caddy-carl\mcp'
    Write-Host "  i CARL MCP source: $carlMcp"
    Write-Host "    Run /caddy:carl-setup inside Claude Code from each workspace to wire CARL."
}

# PAUL: 28 commands + framework + 12 specialist subagents
$paulPkg = Get-ScoopPrefix 'caddy-paul'
if ($paulPkg) {
    Link-One 'PAUL commands'  (Join-Path $commandsDir 'paul')           (Join-Path $paulPkg 'share\caddy-paul\commands\paul')
    Link-One 'PAUL framework' (Join-Path $claudeDir   'paul-framework') (Join-Path $paulPkg 'share\caddy-paul\framework')

    # PAUL specialist subagents (v0.2.0+): per-FILE links, because
    # %USERPROFILE%\.claude\agents\ is a shared directory that may hold the
    # user's own agents — never junction or replace the directory itself.
    # Junctions are directory-only on Windows, so files get hard links
    # (no admin needed, same volume) with a plain copy as the fallback.
    $paulAgents = Join-Path $paulPkg 'share\caddy-paul\agents'
    if (Test-Path -LiteralPath $paulAgents) {
        $agentsDir = Join-Path $claudeDir 'agents'
        New-Item -ItemType Directory -Path $agentsDir -Force | Out-Null
        Get-ChildItem -LiteralPath $paulAgents -Filter 'paul-*.md' | ForEach-Object {
            $dest = Join-Path $agentsDir $_.Name
            if (Test-Path -LiteralPath $dest) {
                $srcHash = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
                $dstHash = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
                if ($srcHash -ne $dstHash) {
                    Write-Host "  ! PAUL agent $($_.Name): $dest differs from the package copy (customized?) - leaving it alone. Move it aside and re-run caddy-link to adopt the package version."
                    return
                }
                Remove-Item -LiteralPath $dest -Force
            }
            try {
                New-Item -ItemType HardLink -Path $dest -Value $_.FullName -Force | Out-Null
                Write-Host "  + PAUL agent $($_.Name) (hardlink)"
            } catch {
                Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
                Write-Host "  + PAUL agent $($_.Name) (copy; re-run caddy-link after upgrades)"
            }
        }
    }
}

# SEED: 6 commands
$seedPkg = Get-ScoopPrefix 'caddy-seed'
if ($seedPkg) {
    Link-One 'SEED commands' (Join-Path $commandsDir 'seed') (Join-Path $seedPkg 'share\caddy-seed\commands\seed')
}

# Skillsmith: 12 commands + specs
$skillsmithPkg = Get-ScoopPrefix 'caddy-skillsmith'
if ($skillsmithPkg) {
    Link-One 'Skillsmith commands' (Join-Path $commandsDir 'skillsmith')        (Join-Path $skillsmithPkg 'share\caddy-skillsmith\commands\skillsmith')
    Link-One 'Skillsmith specs'    (Join-Path $claudeDir   'skillsmith-specs') (Join-Path $skillsmithPkg 'share\caddy-skillsmith\specs')
}

# Aegis: 10 commands + framework
$aegisPkg = Get-ScoopPrefix 'caddy-aegis'
if ($aegisPkg) {
    Link-One 'Aegis commands'  (Join-Path $commandsDir 'aegis') (Join-Path $aegisPkg 'share\caddy-aegis\commands\aegis')
    Link-One 'Aegis framework' (Join-Path $claudeDir   'aegis') (Join-Path $aegisPkg 'share\caddy-aegis\framework')
}

Write-Host "==> Done."
Write-Host ''
Write-Host 'Next: install the Caddy plugin in Claude Code if not already,'
Write-Host 'then run /caddy:base-setup + /caddy:carl-setup inside each'
Write-Host 'workspace where you want full operator-rhythm tools available.'
