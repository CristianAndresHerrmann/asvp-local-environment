[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetDir,
    [string]$ManifestPath = "manifest/components.json",
    [string]$BackendShaOverride = "",
    [string]$FrontendShaOverride = "",
    [string]$BackendUrlOverride = "",
    [string]$FrontendUrlOverride = ""
)

$ErrorActionPreference = "Stop"

$manifest = Get-Content -Raw -Path $ManifestPath | ConvertFrom-Json
if ($manifest.allow_floating_refs -ne $false) {
    throw "Manifest must forbid floating refs"
}

$shaOverrides = @{ backend = $BackendShaOverride; frontend = $FrontendShaOverride }
$urlOverrides = @{ backend = $BackendUrlOverride; frontend = $FrontendUrlOverride }
$floatingRefs = @("main", "master", "develop", "dev", "head", "latest")
$shaRegex = '^[0-9a-f]{40}$'

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

foreach ($name in @("backend", "frontend")) {
    $comp = $manifest.components.$name
    $url = if ($urlOverrides[$name]) { $urlOverrides[$name] } else { [string]$comp.repository_url }
    $sha = if ($shaOverrides[$name]) { $shaOverrides[$name] } else { [string]$comp.commit }

    if ([string]::IsNullOrWhiteSpace($url) -or [string]::IsNullOrWhiteSpace($sha)) {
        throw "Component '${name}' missing URL or commit SHA"
    }
    if ($floatingRefs -contains $sha.ToLowerInvariant() -or $sha -notmatch $shaRegex) {
        throw "Component '${name}' ref '${sha}' rejected: floating refs are forbidden"
    }

    $dest = Join-Path $TargetDir $comp.path
    if (Test-Path $dest) {
        Remove-Item -Recurse -Force $dest
    }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null

    git -C $dest init --quiet
    git -C $dest remote add origin $url
    git -C $dest fetch --depth 1 origin $sha
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to fetch $sha from $url"
    }
    git -C $dest checkout --quiet --detach $sha
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to checkout $sha"
    }

    $head = (git -C $dest rev-parse HEAD).Trim()
    if ($head -ne $sha) {
        throw "HEAD mismatch for ${name}: expected $sha, got $head"
    }
    Write-Output "[assemble] ${name}: checked out exact SHA $head"
}
