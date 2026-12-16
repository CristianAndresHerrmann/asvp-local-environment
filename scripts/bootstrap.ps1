[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

Write-Output "[bootstrap] Checking prerequisites..."
docker compose version | Out-Null
if ($LASTEXITCODE -ne 0) { throw "docker compose is required" }

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Output "[bootstrap] Created root .env from .env.example"
}
if (-not (Test-Path "backend/.env")) {
    Copy-Item "backend/.env.example" "backend/.env"
    Write-Output "[bootstrap] Created backend/.env from backend/.env.example"
}

Write-Output "[bootstrap] Building PHP, Node, Nginx and Docs images..."
docker compose --profile dev --profile tools build web vite proxy docs-builder
if ($LASTEXITCODE -ne 0) { throw "Docker build failed" }

$envContent = Get-Content "backend/.env" -Raw

Write-Output "[bootstrap] Installing backend Composer dependencies from lock..."
New-Item -ItemType Directory -Force -Path "backend/vendor" | Out-Null
docker compose run --rm --no-deps web composer install --no-interaction --prefer-dist
if ($LASTEXITCODE -ne 0) { throw "composer install failed" }

if ($envContent -match '(?m)^APP_KEY=\s*$') {
    Write-Output "[bootstrap] Generating Laravel APP_KEY..."
    docker compose run --rm --no-deps web php artisan key:generate --force
    if ($LASTEXITCODE -ne 0) { throw "key:generate failed" }
}

Write-Output "[bootstrap] Installing frontend npm dependencies from lock..."
docker compose --profile dev run --rm --no-deps vite npm ci --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { throw "frontend npm ci failed" }

Write-Output "[bootstrap] Installing E2E npm dependencies from lock..."
docker compose --profile e2e run --rm --no-deps playwright npm ci --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { throw "e2e npm ci failed" }

Write-Output "[bootstrap] Starting postgres & fixture..."
docker compose up -d postgres fixture
if ($LASTEXITCODE -ne 0) { throw "Failed to start postgres/fixture" }

Write-Output "[bootstrap] Waiting for PostgreSQL health..."
for ($i = 0; $i -lt 30; $i++) {
    $status = docker inspect -f '{{.State.Health.Status}}' (docker compose ps -q postgres) 2>$null
    if ($status -eq "healthy") { break }
    Start-Sleep -Seconds 2
}
if ($status -ne "healthy") { throw "PostgreSQL did not become healthy" }

Write-Output "[bootstrap] Running migrations on dev and test databases..."
docker compose run --rm --no-deps web php artisan migrate --force
if ($LASTEXITCODE -ne 0) { throw "Dev migrations failed" }

Write-Output "[bootstrap] Building compiled frontend assets..."
docker compose --profile tools run --rm frontend-build
if ($LASTEXITCODE -ne 0) { throw "Frontend build failed" }

Write-Output "[bootstrap] Ensuring local TLS certificates exist and cover all domains..."
& "$PSScriptRoot\setup-tls.ps1" -NoHostInstall
if ($LASTEXITCODE -ne 0) { throw "TLS certificate generation failed" }

Write-Output "[bootstrap] Building local documentation site..."
& "$PSScriptRoot\build-docs.ps1"
if ($LASTEXITCODE -ne 0) { throw "Documentation build failed" }

Write-Output "[bootstrap] Starting web, worker & proxy..."
docker compose up -d web worker proxy
if ($LASTEXITCODE -ne 0) { throw "Failed to start web, worker & proxy" }

Write-Output "[bootstrap] Done. Web available at https://asvp.local.com (fallback: http://127.0.0.1:8888) and docs at https://docs.asvp.local.com"
