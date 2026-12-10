[CmdletBinding()]
param(
    [string]$ManifestPath = "manifest/components.json",
    [switch]$Strict,
    [string]$BackendShaOverride = "",
    [string]$FrontendShaOverride = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ManifestPath)) {
    throw "Manifest not found: $ManifestPath"
}

$manifest = Get-Content -Raw -Path $ManifestPath | ConvertFrom-Json
if ($manifest.allow_floating_refs -ne $false) {
    throw "Manifest must set allow_floating_refs = false"
}

$overrides = @{
    backend  = $BackendShaOverride
    frontend = $FrontendShaOverride
}

$floatingRefs = @("main", "master", "develop", "dev", "head", "latest")
$shaRegex = '^[0-9a-f]{40}$'

foreach ($name in @("backend", "frontend")) {
    $comp = $manifest.components.$name
    if ($null -eq $comp) {
        throw "Missing component '$name' in manifest"
    }

    $sha = if ($overrides[$name]) { $overrides[$name] } else { [string]$comp.commit }
    $url = [string]$comp.repository_url

    if ([string]::IsNullOrWhiteSpace($sha) -and -not $Strict) {
        Write-Output "[manifest] ${name}: pending initial remote push (commit unset, non-strict mode)"
        continue
    }

    if ([string]::IsNullOrWhiteSpace($url)) {
        throw "Component '${name}' requires repository_url in strict mode"
    }

    if ($floatingRefs -contains $sha.ToLowerInvariant() -or $sha -notmatch $shaRegex) {
        throw "Component '${name}' has invalid or floating commit ref '${sha}'. Must be a 40-char lowercase hex SHA."
    }

    Write-Output "[manifest] ${name}: valid pinned SHA $sha ($url)"
}
exit 0
