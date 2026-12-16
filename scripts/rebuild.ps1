[CmdletBinding()]
param(
    [switch]$Compiled,
    [switch]$Dev
)

$ErrorActionPreference = "Stop"
Write-Output "[asvp] Rebuilding images and recreating services..."
docker compose --profile dev --profile tools build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& "$PSScriptRoot\up.ps1" -Compiled:$Compiled -Dev:$Dev
exit $LASTEXITCODE
