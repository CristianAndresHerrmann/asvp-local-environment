[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("asvp-smoke-fixture-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null

try {
    # Create a real temporary Git repository for the fixture so commit_sha is an authentic Git HEAD
    git -C $tempRoot init --quiet
    git -C $tempRoot config user.name "ASVP Smoke"
    git -C $tempRoot config user.email "asvp-smoke@local.test"
    Copy-Item "fixture/fixture.json" (Join-Path $tempRoot "fixture.json")
    Copy-Item "fixture/server.mjs" (Join-Path $tempRoot "server.mjs")
    git -C $tempRoot add fixture.json server.mjs
    git -C $tempRoot commit --quiet -m "chore: fixture snapshot for I1-03 technical smoke"
    $fixtureSha = (git -C $tempRoot rev-parse HEAD).Trim()
    Write-Output "[smoke] Temporary fixture repo SHA: $fixtureSha"

    # 1. Run 'ok' variant -> expect execution_status=completed, criterion_verdict=passed
    $okJson = docker compose exec -T web php artisan asvp:smoke:run `
        --repo="asvp-fixture-temp" `
        --sha="$fixtureSha" `
        --variant="ok" `
        --timeout=30 `
        --json
    if ($LASTEXITCODE -ne 0) { throw "Smoke run (ok) failed: $okJson" }
    $okRun = $okJson | ConvertFrom-Json
    Write-Output "[smoke] Run OK: id=$($okRun.id) status=$($okRun.execution_status) verdict=$($okRun.criterion_verdict) sha256=$($okRun.evidence_sha256)"

    if ($okRun.execution_status -ne "completed" -or $okRun.criterion_verdict -ne "passed") {
        throw "Unexpected result for ok variant"
    }

    # 2. Run 'mismatch' variant -> expect execution_status=completed, criterion_verdict=failed
    $mmJson = docker compose exec -T web php artisan asvp:smoke:run `
        --repo="asvp-fixture-temp" `
        --sha="$fixtureSha" `
        --variant="mismatch" `
        --timeout=30 `
        --json
    if ($LASTEXITCODE -ne 0) { throw "Smoke run (mismatch) failed: $mmJson" }
    $mmRun = $mmJson | ConvertFrom-Json
    Write-Output "[smoke] Run MISMATCH: id=$($mmRun.id) status=$($mmRun.execution_status) verdict=$($mmRun.criterion_verdict) sha256=$($mmRun.evidence_sha256)"

    if ($mmRun.execution_status -ne "completed" -or $mmRun.criterion_verdict -ne "failed") {
        throw "Unexpected result for mismatch variant: job completion and criterion verdict must be separated"
    }

    # 3. Recreate containers WITHOUT deleting volumes
    Write-Output "[persistence] Recreating containers (docker compose down && up -d, preserving volumes)..."
    docker compose --profile dev --profile e2e down
    if ($LASTEXITCODE -ne 0) { throw "docker compose down failed" }

    docker compose up -d postgres fixture web worker proxy
    if ($LASTEXITCODE -ne 0) { throw "docker compose up -d failed" }

    # Wait for web healthcheck
    $webHealthy = $false
    for ($i = 0; $i -lt 30; $i++) {
        $cid = docker compose ps -q web
        $health = docker inspect -f '{{.State.Health.Status}}' $cid 2>$null
        if ($health -eq "healthy") { $webHealthy = $true; break }
        Start-Sleep -Seconds 2
    }
    if (-not $webHealthy) { throw "web container did not become healthy after recreation" }

    $appPort = "8888"
    if (Test-Path ".env") {
        $m = Select-String -Path ".env" -Pattern '^APP_PORT=(\d+)'
        if ($m) { $appPort = $m.Matches[0].Groups[1].Value }
    }

    # 4. Recover by ID without re-executing or regenerating
    foreach ($entry in @($okRun, $mmRun)) {
        $verJson = docker compose exec -T web php artisan asvp:smoke:verify $entry.id --expected-sha256="$($entry.evidence_sha256)" --json
        if ($LASTEXITCODE -ne 0) { throw "Verification after recreation failed for $($entry.id): $verJson" }
        $ver = $verJson | ConvertFrom-Json
        Write-Output "[persistence] Verified $($entry.id): exists=$($ver.exists) matches=$($ver.matches_stored_hash) bytes=$($ver.computed_size_bytes) sha256=$($ver.computed_sha256)"

        $resp = Invoke-WebRequest -Uri "http://127.0.0.1:${appPort}/smoke-runs/$($entry.id)" -UseBasicParsing -TimeoutSec 15
        if ($resp.StatusCode -ne 200) { throw "HTTP GET /smoke-runs/$($entry.id) returned $($resp.StatusCode)" }
    }

    Write-Output "[persistence] PASS: Both smoke runs and their exact evidence bytes survived container recreation."
}
finally {
    if (Test-Path $tempRoot) {
        Remove-Item -Recurse -Force $tempRoot
    }
}
