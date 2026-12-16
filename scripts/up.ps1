[CmdletBinding()]
param(
    [switch]$Compiled,
    [switch]$Dev,
    [switch]$SkipDocs
)

$ErrorActionPreference = "Stop"

$certPath = "docker/nginx/certs/local.com.crt"
$certPrevMtime = if (Test-Path $certPath) { (Get-Item $certPath).LastWriteTimeUtc } else { $null }

& "$PSScriptRoot\setup-tls.ps1" -NoHostInstall
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$certNewMtime = if (Test-Path $certPath) { (Get-Item $certPath).LastWriteTimeUtc } else { $null }
$certChanged = ($null -eq $certPrevMtime) -or ($certNewMtime -ne $certPrevMtime)

if (-not $SkipDocs) {
    Write-Output "[asvp] Ensuring local documentation site is up to date..."
    & "$PSScriptRoot\build-docs.ps1"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if ($Compiled -and -not $Dev) {
    Write-Output "[asvp] Ensuring compiled frontend assets without Vite..."
    docker compose --profile dev stop vite | Out-Null
    docker compose --profile tools run --rm frontend-build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    docker compose up -d postgres fixture web worker proxy
} else {
    Write-Output "[asvp] Starting services with Vite HMR (hot reload)..."
    docker compose --profile dev up -d postgres fixture web worker vite proxy
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($certChanged) {
    $proxyId = (docker compose ps -q proxy 2>$null)
    if ($proxyId) {
        Write-Output "[asvp] Reloading proxy to apply updated TLS certificate..."
        docker compose exec -T proxy nginx -s reload | Out-Null
    }
}

Write-Output "[asvp] Services running. Web: https://asvp.local.com | Docs: https://docs.asvp.local.com"
exit 0
