[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Write-Output "[asvp] Stopping containers (preserving persistent volumes)..."
docker compose --profile dev --profile e2e down
exit $LASTEXITCODE
