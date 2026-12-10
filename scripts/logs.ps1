[CmdletBinding()]
param(
    [string]$Service = "",
    [int]$Tail = 100,
    [switch]$Follow
)

$ErrorActionPreference = "Stop"
$argsList = @("compose", "--profile", "dev", "logs", "--tail", "$Tail")
if ($Follow) { $argsList += "-f" }
if ($Service) { $argsList += $Service }

& docker @argsList
exit $LASTEXITCODE
