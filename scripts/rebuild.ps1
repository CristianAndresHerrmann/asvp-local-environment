[CmdletBinding()]
param(
    [switch]$Dev
)

$ErrorActionPreference = "Stop"
Write-Output "[asvp] Rebuilding images and recreating services..."
docker compose --profile dev build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& "$PSScriptRoot\up.ps1" -Dev:$Dev
exit $LASTEXITCODE
