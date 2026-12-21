<#
    deploy.ps1 - Deploy Shatter to the WoW: Forever AddOns folder.

    Usage:
        pwsh Tools/deploy.ps1
        pwsh Tools/deploy.ps1 -SiblingLibs  # ...with ..\LibGlass as it is
        pwsh Tools/deploy.ps1 -Probe        # ...and ShatterProbe (needs ../ForeverProbe)
        pwsh Tools/deploy.ps1 -ProbeOnly    # just ShatterProbe
        pwsh Tools/deploy.ps1 -AddOnsPath "D:\Games\WoW\_forever_\Interface\AddOns"

    TOC-driven: the deployed folder gets Shatter.toc, LICENSE and exactly the
    files the TOC loads, each at its own relative path (Data\, Mail\, Modes\,
    UI\, Integrations\ are created as needed). A file the TOC names that is
    missing, or differs in case from the TOC line, fails the deploy before
    anything is copied - the client would load nothing for it, silently.

    Files are copied one by one, never whole directories onto same-named
    destination directories (that is how a nested UI\UI appears).

    The TBC addon lives in _anniversary_ under the same folder name. This script
    refuses that client: the Forever build there would overwrite the TBC one.

    The embedded LibGlass-1.0 (the TOC's Libs\ line) is not in this repo: it
    comes from a LibGlass checkout through that library's own Tools\deploy.ps1,
    first. Which checkout (#84): by default a clean, cached copy at the .pkgmeta
    pin, what the release ships, made by the shared Use-LibAt.ps1 -Pin -KeepSet
    (References\Tools), which prints its commit. If the pin can't be resolved,
    nothing is deployed. $env:LIBGLASS wins when it's set, so
    Use-LibAt.ps1 -Lib LibGlass -PR <n> -Deploy deploys that pull request.
    -SiblingLibs skips the pin, to try local library work: $env:LIBGLASS, else
    ..\LibGlass, on whatever branch it is. A checkout off the pin is a warning,
    not a failure: it tests a library the release won't ship.

    ShatterProbe goes through the ForeverProbe checkout's own
    Tools\deploy.ps1 -Module ($env:FOREVERPROBE, else ..\ForeverProbe; #83).
#>

param(
    [string]$AddOnsPath = "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns",
    # ...and ShatterProbe (Tools\ShatterProbe), a ForeverProbe module.
    [switch]$Probe,
    # Just ShatterProbe.
    [switch]$ProbeOnly,
    # LibGlass from the sibling checkout, not at its .pkgmeta pin.
    [switch]$SiblingLibs
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot

if ($AddOnsPath -match '_anniversary_') {
    throw "Refusing to deploy the Forever build into the TBC Anniversary client ($AddOnsPath)."
}
if (-not (Test-Path -LiteralPath $AddOnsPath)) {
    throw "AddOns path not found: $AddOnsPath"
}

$ForeverProbe = if ($env:FOREVERPROBE) { $env:FOREVERPROBE } else { Join-Path (Split-Path -Parent $RepoRoot) "ForeverProbe" }

# ShatterProbe is a ForeverProbe module, and ForeverProbe's deploy.ps1 -Module
# does it all (#83): it checks the module (its dependency on the host, its
# files, luac -p), copies nothing when it refuses, deploys the host first,
# lints the module's globals, stamps the copied TOC with the commit and removes
# files the module no longer lists.
function Deploy-Probe {
    $hostDeploy = Join-Path $ForeverProbe "Tools\deploy.ps1"
    if (-not (Test-Path -LiteralPath $hostDeploy)) {
        throw "ForeverProbe checkout not found at $ForeverProbe (or set `$env:FOREVERPROBE)"
    }
    # A checkout from before ForeverProbe#47 has no -Module: PowerShell would put
    # the argument in $args, deploy only the host and exit 0.
    if (-not (Get-Command -Name $hostDeploy).Parameters.ContainsKey("Module")) {
        throw "ForeverProbe at $ForeverProbe has no deploy.ps1 -Module (ForeverProbe#47): update that checkout"
    }
    & pwsh -NoProfile -File $hostDeploy -AddOnsPath $AddOnsPath -Module (Join-Path $RepoRoot "Tools\ShatterProbe")
    if ($LASTEXITCODE -ne 0) { throw "ForeverProbe's deploy refused ShatterProbe (above)" }
    Write-Host "  in game: /reload, then /fp steps sh skill or /fp steps sh refuse" -ForegroundColor Yellow
}

if ($ProbeOnly) {
    Deploy-Probe
    exit 0
}

$tocPath = Join-Path $RepoRoot "Shatter.toc"
$tocLines = Get-Content -LiteralPath $tocPath
if (-not ($tocLines | Where-Object { $_ -match '^##\s*Interface:\s*16001\s*$' })) {
    throw "Shatter.toc is not a Forever TOC (## Interface: 16001 missing)."
}

# Every non-blank, non-# line is a file the client loads, relative to the TOC.
# Libs\ lines are the embedded library's, deployed by its own deploy.ps1.
$files = @()
foreach ($line in $tocLines) {
    $entry = $line.Trim()
    if ($entry -eq "" -or $entry.StartsWith("#") -or $entry.StartsWith("Libs\")) { continue }
    $files += $entry
}

# Bindings.xml loads from the addon folder by name, never from the TOC (#35).
$files += "Bindings.xml"

# Validate everything first: a half-copied addon is worse than none.
$missing = @()
foreach ($rel in $files) {
    $src = Join-Path $RepoRoot $rel
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { $missing += $rel; continue }
    # Windows paths are case-insensitive; the packaged zip and other clients
    # are not. Compare each segment against what is really on disk.
    $dir = $RepoRoot
    foreach ($segment in ($rel -split '\\')) {
        $actual = (Get-ChildItem -LiteralPath $dir -Force | Where-Object { $_.Name -ieq $segment } | Select-Object -First 1).Name
        if ($actual -cne $segment) { $missing += "$rel (case: on disk '$actual')"; break }
        $dir = Join-Path $dir $actual
    }
}
if ($missing.Count -gt 0) {
    throw "Shatter.toc names files that are missing or differ in case:`n  " + ($missing -join "`n  ")
}

# LibGlass at its .pkgmeta pin (#84). Use-LibAt.ps1 -PassThru returns the path
# (a variable already set is kept and returned as it is) and sets nothing, so
# the caller's session is untouched. A pin that doesn't resolve stops here,
# before anything is copied: only -SiblingLibs reads the sibling.
if ($SiblingLibs) {
    $LibGlass = if ($env:LIBGLASS) { $env:LIBGLASS } else { Join-Path (Split-Path -Parent $RepoRoot) "LibGlass" }
} else {
    $useLibAt = "C:\Projects\WoW\References\Tools\Use-LibAt.ps1"
    Write-Host "LibGlass at its .pkgmeta pin (-SiblingLibs for the sibling checkout):" -ForegroundColor Cyan
    $libs = $null
    try {
        $global:LASTEXITCODE = 0
        $libs = & $useLibAt -Repo $RepoRoot -Pin -KeepSet -PassThru |
            Where-Object { $_ -is [Collections.IDictionary] } | Select-Object -Last 1
        if ($LASTEXITCODE -ne 0) { $libs = $null }
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
    if (-not ($libs -and $libs["LIBGLASS"])) {
        throw "LibGlass's .pkgmeta pin could not be resolved by $useLibAt; nothing was deployed (-SiblingLibs deploys the sibling checkout)."
    }
    $LibGlass = $libs["LIBGLASS"]
}
if (-not (Test-Path -LiteralPath (Join-Path $LibGlass "Tools\deploy.ps1"))) {
    throw "LibGlass checkout not found at $LibGlass (clone github.com/Spotnick2/LibGlass there, or set `$env:LIBGLASS)."
}
. (Join-Path $PSScriptRoot "LibGlassPin.ps1")
Write-LibGlassPinStatus $RepoRoot $LibGlass "this deploy tests a library the release won't ship"
& pwsh -NoProfile -File (Join-Path $LibGlass "Tools\deploy.ps1") -Addon Shatter -AddOnsPath $AddOnsPath
if ($LASTEXITCODE -ne 0) { throw "LibGlass deploy refused; Shatter was not touched." }

$dest = Join-Path $AddOnsPath "Shatter"
Write-Host "Deploying Shatter (Forever) -> $dest" -ForegroundColor Cyan

foreach ($rel in @("Shatter.toc", "LICENSE") + $files) {
    $src = Join-Path $RepoRoot $rel
    $target = Join-Path $dest $rel
    $targetDir = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $src -Destination $target -Force
}
Write-Host "  copied $($files.Count + 2) files" -ForegroundColor DarkGray

# Files an older deploy left behind that the TOC no longer loads are harmless to
# the client but misleading when diagnosing; name them rather than delete.
$expected = @{}
foreach ($rel in @("Shatter.toc", "LICENSE") + $files) { $expected[$rel.ToLowerInvariant()] = $true }
foreach ($item in Get-ChildItem -LiteralPath $dest -Recurse -File | Where-Object { $_.FullName -notlike (Join-Path $dest "Libs\*") }) {
    $rel = $item.FullName.Substring($dest.Length + 1)
    if (-not $expected.ContainsKey($rel.ToLowerInvariant())) {
        Write-Host "  note: $rel is in the deployed folder but not in the TOC" -ForegroundColor DarkYellow
    }
}

# The packager substitutes @project-version@ at release time. Substitute in the
# DEPLOYED copy only; editing the repo copy is how a literal version gets
# committed over the token.
$rev = $null
if (Get-Command git -ErrorAction SilentlyContinue) {
    try { $rev = (git -C $RepoRoot rev-parse --short HEAD 2>$null) } catch { $rev = $null }
}
$label = if ($rev) { "dev-$rev" } else { "dev" }
$deployedToc = Join-Path $dest "Shatter.toc"
(Get-Content -LiteralPath $deployedToc -Raw).Replace('@project-version@', $label) |
    Set-Content -LiteralPath $deployedToc -NoNewline
Write-Host "  version -> $label (deployed copy only)" -ForegroundColor DarkGray

if ($Probe) { Deploy-Probe }

Write-Host "Done." -ForegroundColor Green
Write-Host ""
Write-Host "In-game:" -ForegroundColor Yellow
Write-Host "  /console scriptErrors 1   (errors are OFF by default on this client)"
Write-Host "  /reload"
Write-Host "  /shatter"
