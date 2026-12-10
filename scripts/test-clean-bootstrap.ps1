[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$tempBase = Join-Path $env:TEMP ("asvp-clean-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$remotesDir = Join-Path $tempBase "remotes"
$workDir = Join-Path $tempBase "checkout"
$projName = "asvp_clean_" + [guid]::NewGuid().ToString("N").Substring(0, 6)

New-Item -ItemType Directory -Force -Path $remotesDir, $workDir | Out-Null

function New-TempBareRepo {
    param([string]$SourceDir, [string]$Name)
    $stage = Join-Path $tempBase ("stage-" + $Name)
    $bare = Join-Path $remotesDir ($Name + ".git")
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    robocopy $SourceDir $stage /E /XD .git vendor node_modules dist coverage test-results playwright-report storage\app\evidence /XF .env | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed for $Name" }

    git -C $stage init --quiet
    git -C $stage config user.name "ASVP Clean Test"
    git -C $stage config user.email "asvp-clean@local.test"
    git -C $stage add .
    git -C $stage commit --quiet -m "chore: initial snapshot $Name"
    $sha1 = (git -C $stage rev-parse HEAD).Trim()

    # Second commit to test candidate SHA + pinned SHA assembly
    Add-Content -Path (Join-Path $stage "README.md") -Value "`n<!-- candidate check -->" -ErrorAction SilentlyContinue
    if (-not (Test-Path (Join-Path $stage "README.md"))) {
        Set-Content -Path (Join-Path $stage "README.md") -Value "# $Name`n"
    }
    git -C $stage add README.md
    git -C $stage commit --quiet -m "chore: candidate commit $Name"
    $sha2 = (git -C $stage rev-parse HEAD).Trim()

    git clone --quiet --bare $stage $bare
    return @{ Url = $bare; PinnedSha = $sha1; CandidateSha = $sha2 }
}

try {
    Write-Output "[clean] Creating temporary bare repos in $tempBase..."
    $beInfo = New-TempBareRepo -SourceDir (Resolve-Path ".\backend").Path -Name "backend"
    $feInfo = New-TempBareRepo -SourceDir (Resolve-Path ".\frontend").Path -Name "frontend"

    # Copy root files cleanly (no .git, no backend/frontend, no .env)
    robocopy (Resolve-Path ".").Path $workDir /E /XD .git backend frontend backups artifacts reports tests\e2e\node_modules tests\e2e\test-results tests\e2e\playwright-report /XF .env | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed for root" }

    # 1. Verify floating ref rejection
    Write-Output "[clean] Verifying manifest rejects floating refs..."
    $floatingFailed = $false
    try {
        & "$PSScriptRoot\validate-manifest.ps1" -Strict -BackendShaOverride "main" -FrontendShaOverride $feInfo.PinnedSha | Out-Null
    } catch {
        $floatingFailed = $true
    }
    if (-not $floatingFailed) { throw "Floating ref 'main' was NOT rejected!" }
    Write-Output "[clean] Floating ref 'main' rejected as expected."

    # 2. Assemble candidate backend SHA + pinned frontend SHA
    Write-Output "[clean] Assembling backend candidate ($($beInfo.CandidateSha)) + frontend pinned ($($feInfo.PinnedSha))..."
    & "$PSScriptRoot\assemble-components.ps1" `
        -TargetDir $workDir `
        -BackendShaOverride $beInfo.CandidateSha `
        -FrontendShaOverride $feInfo.PinnedSha `
        -BackendUrlOverride $beInfo.Url `
        -FrontendUrlOverride $feInfo.Url

    # 3. Clean-checkout Compose bootstrap using isolated project name & ports
    Push-Location $workDir
    try {
        Copy-Item ".env.example" ".env"
        (Get-Content ".env") `
            -replace '^APP_PORT=.*', 'APP_PORT=18080' `
            -replace '^VITE_PORT=.*', 'VITE_PORT=15173' | Set-Content ".env"
        Copy-Item "backend\.env.example" "backend\.env"

        $env:COMPOSE_PROJECT_NAME = $projName
        New-Item -ItemType Directory -Force -Path (Join-Path $workDir "backend\vendor") | Out-Null
        docker compose run --rm --no-deps web sh -c "composer install --no-interaction --prefer-dist && php artisan key:generate --force"
        if ($LASTEXITCODE -ne 0) { throw "Clean composer install failed" }

        docker compose --profile dev run --rm --no-deps vite npm ci --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { throw "Clean frontend npm ci failed" }

        docker compose up -d postgres fixture
        if ($LASTEXITCODE -ne 0) { throw "Clean postgres/fixture up failed" }

        for ($i = 0; $i -lt 30; $i++) {
            $pgId = docker compose ps -q postgres
            $h = docker inspect -f '{{.State.Health.Status}}' $pgId 2>$null
            if ($h -eq "healthy") { break }
            Start-Sleep -Seconds 2
        }

        docker compose run --rm --no-deps web php artisan migrate --force
        if ($LASTEXITCODE -ne 0) { throw "Clean migrations failed" }

        docker compose --profile tools run --rm frontend-build
        if ($LASTEXITCODE -ne 0) { throw "Clean frontend build failed" }

        docker compose up -d web worker
        if ($LASTEXITCODE -ne 0) { throw "Clean web/worker up failed" }

        for ($i = 0; $i -lt 30; $i++) {
            $webId = docker compose ps -q web
            $h = docker inspect -f '{{.State.Health.Status}}' $webId 2>$null
            if ($h -eq "healthy") { break }
            Start-Sleep -Seconds 2
        }

        $smokeJson = docker compose exec -T web php artisan asvp:smoke:run --repo="clean-test" --sha="$($beInfo.CandidateSha)" --variant="ok" --timeout=30 --json
        if ($LASTEXITCODE -ne 0) { throw "Clean smoke failed: $smokeJson" }
        $smoke = $smokeJson | ConvertFrom-Json
        $verJson = docker compose exec -T web php artisan asvp:smoke:verify $smoke.id --expected-sha256="$($smoke.evidence_sha256)" --json
        if ($LASTEXITCODE -ne 0) { throw "Clean verify failed: $verJson" }

        Write-Output "[clean] PASS: Clean-checkout bootstrap, migrations, build, smoke & verify succeeded (run=$($smoke.id))."
    }
    finally {
        docker compose --profile dev --profile e2e down -v --remove-orphans 2>$null | Out-Null
        Remove-Item Env:COMPOSE_PROJECT_NAME -ErrorAction SilentlyContinue
        Pop-Location
    }
}
finally {
    if (Test-Path $tempBase) {
        Start-Sleep -Seconds 2
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tempBase
    }
}
