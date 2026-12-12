[CmdletBinding()]
param(
    [switch]$Dev
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path "docker/nginx/certs/local.com.crt")) {
    Write-Output "[asvp] Generating local TLS certificates..."
    & "$PSScriptRoot\setup-tls.ps1" -NoHostInstall
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

if ($Dev) {
    Write-Output "[asvp] Starting services with Vite HMR (dev profile)..."
    docker compose --profile dev up -d postgres fixture web worker vite proxy
} else {
    Write-Output "[asvp] Ensuring compiled frontend assets without Vite..."
    docker compose --profile tools run --rm frontend-build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    docker compose up -d postgres fixture web worker proxy
}
exit $LASTEXITCODE
