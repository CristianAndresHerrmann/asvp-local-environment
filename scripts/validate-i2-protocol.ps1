[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$rootPath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$nodeImage = "node:24.24.0-trixie-slim@sha256:dba4ec110a0d6a2f5c030319586a231e634325e344b80577e25f9cbf303aa6f7"

Write-Output "=== [I2-01 1/2] Validating frozen protocol manifest, obligations, cases and hashes ==="
docker run --rm --network none --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges:true --user node `
    -v "${rootPath}:/work:ro" -w /work `
    $nodeImage `
    node /work/experiments/i2/validate-protocol.mjs
if ($LASTEXITCODE -ne 0) { throw "I2-01 protocol validation failed" }

Write-Output "=== [I2-01 2/2] Running I2-01 protocol and contract tests (node --test) ==="
docker run --rm --network none --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges:true --user node `
    -v "${rootPath}:/work:ro" -w /work `
    $nodeImage `
    node --test /work/experiments/i2/protocol.test.mjs
if ($LASTEXITCODE -ne 0) { throw "I2-01 protocol tests failed" }

Write-Output "=== I2-01 PROTOCOL VALIDATION PASSED ==="
