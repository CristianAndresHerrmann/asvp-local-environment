[CmdletBinding()]
param(
    [string]$OutputDir = ""
)

$ErrorActionPreference = "Stop"

if (-not $OutputDir) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutputDir = Join-Path (Join-Path (Get-Location).Path "backups") $stamp
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$absOut = (Resolve-Path $OutputDir).Path

$dbName = if ($env:DB_DATABASE) { $env:DB_DATABASE } else { "asvp_dev" }
$pgUser = if ($env:POSTGRES_ADMIN_USER) { $env:POSTGRES_ADMIN_USER } else { "postgres" }

Write-Output "[backup] Dumping PostgreSQL database '$dbName'..."
docker compose exec -T postgres sh -c "pg_dump -U '$pgUser' -Fc -f /tmp/asvp_postgres.dump '$dbName'"
if ($LASTEXITCODE -ne 0) { throw "pg_dump failed" }
docker compose cp postgres:/tmp/asvp_postgres.dump (Join-Path $absOut "postgres.dump")
if ($LASTEXITCODE -ne 0) { throw "docker compose cp dump failed" }
docker compose exec -T postgres rm -f /tmp/asvp_postgres.dump | Out-Null

$evVolume = (docker volume ls -q --filter "label=com.docker.compose.project=asvp" --filter "label=com.docker.compose.volume=asvp_evidence_data" | Select-Object -First 1)
if (-not $evVolume) { $evVolume = "asvp_asvp_evidence_data" }

Write-Output "[backup] Archiving evidence volume '$evVolume'..."
docker run --rm `
    -v "${evVolume}:/source:ro" `
    -v "${absOut}:/backup" `
    postgres:18.7-trixie@sha256:64c8b0d31e4ab6ea665e8426ea406a94bf52de3c05b3a4a8bf713704eefa9328 `
    tar -czf /backup/evidence.tar.gz -C /source .
if ($LASTEXITCODE -ne 0) { throw "evidence archive failed" }

$dumpHash = (Get-FileHash -Algorithm SHA256 (Join-Path $absOut "postgres.dump")).Hash.ToLowerInvariant()
$evHash = (Get-FileHash -Algorithm SHA256 (Join-Path $absOut "evidence.tar.gz")).Hash.ToLowerInvariant()

"$dumpHash  postgres.dump`n$evHash  evidence.tar.gz`n" | Set-Content -Encoding ascii (Join-Path $absOut "SHA256SUMS")
Write-Output "[backup] Completed at $absOut"
Write-Output "  postgres.dump   sha256=$dumpHash"
Write-Output "  evidence.tar.gz sha256=$evHash"
