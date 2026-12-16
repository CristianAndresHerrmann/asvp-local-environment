[CmdletBinding()]
param(
    [switch]$Compiled,
    [switch]$Dev
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path "docker/nginx/certs/local.com.crt")) {
    Write-Output "[asvp] Generating local TLS certificates..."
    & "$PSScriptRoot\setup-tls.ps1" -NoHostInstall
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
exit $LASTEXITCODE
