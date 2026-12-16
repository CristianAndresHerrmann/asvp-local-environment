[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

Write-Output "=== [I1-04 0/5] Ensure database migrations are up to date ==="
docker compose exec -T web php artisan migrate --force
if ($LASTEXITCODE -ne 0) { throw "php artisan migrate failed" }

Write-Output "=== [I1-04 1/5] Reservations regression (10/10 vs cases.json) ==="
$regJson = docker compose exec -T web php artisan asvp:regression:reservas --json
if ($LASTEXITCODE -ne 0) { throw "Reservations regression failed: $regJson" }
$reg = $regJson | ConvertFrom-Json
if (-not $reg.all_matched) {
    throw "Reservations regression did not match all 10 cases ($($reg.matched)/$($reg.total))"
}
Write-Output "[reservas] PASS: $($reg.matched)/$($reg.total) matched in $($reg.duration_ms) ms"

Write-Output "=== [I1-04 2/5] Playwright E2E (I1-04 coupon verification flow) ==="
docker compose --profile e2e run --rm playwright npx playwright test tests/coupon-verification.spec.ts
if ($LASTEXITCODE -ne 0) { throw "Playwright E2E failed" }

Write-Output "=== [I1-04 3/5] Collect latest verification run IDs ==="
$latestIdsRaw = docker compose exec -T web php -r "require 'vendor/autoload.php'; `$app = require 'bootstrap/app.php'; `$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); echo json_encode(App\Models\VerificationRun::query()->orderByDesc('created_at')->limit(3)->pluck('id')->all());"
if ($LASTEXITCODE -ne 0) { throw "Failed to query VerificationRun IDs" }
$runIds = $latestIdsRaw | ConvertFrom-Json
if ($runIds.Count -eq 0) { throw "No VerificationRun records found after E2E" }
Write-Output "[runs] Found latest run IDs: $($runIds -join ', ')"

Write-Output "=== [I1-04 4/5] Recreate containers WITHOUT deleting volumes ==="
docker compose --profile dev --profile e2e down
if ($LASTEXITCODE -ne 0) { throw "docker compose down failed" }

docker compose up -d postgres fixture web worker proxy
if ($LASTEXITCODE -ne 0) { throw "docker compose up -d failed" }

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

Write-Output "=== [I1-04 5/5] Verify byte-for-byte SHA-256 integrity & HTTP 200 after recreation ==="
$verifiedRuns = @()
foreach ($id in $runIds) {
    $verRaw = docker compose exec -T web php artisan asvp:verify:run-integrity $id --json
    if ($LASTEXITCODE -ne 0) { throw "Integrity check failed for run ${id}: $verRaw" }
    $ver = $verRaw | ConvertFrom-Json
    if (-not $ver.all_valid) { throw "Run ${id} has invalid or missing evidence bytes" }

    $resp = Invoke-WebRequest -Uri "http://127.0.0.1:${appPort}/runs/${id}" -UseBasicParsing -TimeoutSec 15
    if ($resp.StatusCode -ne 200) { throw "HTTP GET /runs/${id} returned $($resp.StatusCode)" }

    $verifiedRuns += $ver
    Write-Output "[integrity] Run ${id}: verdict=$($ver.criterion_verdict) evidences=$($ver.evidence_count) all_valid=$($ver.all_valid)"
}

$rootSha = (git rev-parse HEAD).Trim()
$beSha = (git -C backend rev-parse HEAD).Trim()
$feSha = (git -C frontend rev-parse HEAD).Trim()

$summary = [ordered]@{
    revisions = [ordered]@{
        root = $rootSha
        backend = $beSha
        frontend = $feSha
    }
    reservations_regression = [ordered]@{
        matched = $reg.matched
        total = $reg.total
        duration_ms = $reg.duration_ms
    }
    verified_runs = $verifiedRuns
    external_cost_usd = "0.0000"
}

Write-Output "=== I1-04 VERIFICATION SUMMARY JSON ==="
$summary | ConvertTo-Json -Depth 6
