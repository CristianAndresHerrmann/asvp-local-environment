[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$bePath = (Resolve-Path ".\backend").Path
$fePath = (Resolve-Path ".\frontend").Path
$rootPath = (Resolve-Path ".").Path

Write-Output "=== [1/6] Root Git separation & manifest/compose ==="
$trackedChild = git ls-files backend frontend
if ($trackedChild) { throw "Root git index contains child files or gitlinks: $trackedChild" }
& "$PSScriptRoot\validate-manifest.ps1"
docker compose config --quiet
if ($LASTEXITCODE -ne 0) { throw "docker compose config failed" }

Write-Output "=== [2/6] actionlint & Gitleaks (all 3 repos) ==="
foreach ($repo in @($rootPath, $bePath, $fePath)) {
    docker run --rm -v "${repo}:/repo:ro" -w /repo `
        rhysd/actionlint:1.7.12@sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667
    if ($LASTEXITCODE -ne 0) { throw "actionlint failed in $repo" }

    docker run --rm -v "${repo}:/repo:ro" `
        zricethezav/gitleaks:v8.30.1@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f `
        detect --no-git --source=/repo --verbose --redact
    if ($LASTEXITCODE -ne 0) { throw "gitleaks failed in $repo" }
}

Write-Output "=== [3/6] Trivy config & images ==="
docker run --rm -v "${rootPath}:/work:ro" `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    config --exit-code 1 --severity HIGH,CRITICAL /work/docker
if ($LASTEXITCODE -ne 0) { throw "trivy config /work/docker failed" }

docker run --rm -v "${rootPath}:/work:ro" `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    config --exit-code 1 --severity HIGH,CRITICAL /work/compose.yaml
if ($LASTEXITCODE -ne 0) { throw "trivy config /work/compose.yaml failed" }

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed asvp-php:local
if ($LASTEXITCODE -ne 0) { throw "trivy image failed for asvp-php:local" }

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock -v "${rootPath}\.trivyignore:/work/.trivyignore:ro" `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed --ignorefile /work/.trivyignore asvp-node:local
if ($LASTEXITCODE -ne 0) { throw "trivy image failed for asvp-node:local" }

docker compose --profile tools build docs-builder
if ($LASTEXITCODE -ne 0) { throw "docker compose build docs-builder failed" }

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed asvp-nginx:local
if ($LASTEXITCODE -ne 0) { throw "trivy image failed for asvp-nginx:local" }

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock `
    aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 `
    image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed asvp-docs:local
if ($LASTEXITCODE -ne 0) { throw "trivy image failed for asvp-docs:local" }

Write-Output "=== [4/6] Backend QA & Pest ==="
docker compose run --rm --no-deps web sh -c "
  composer validate --strict &&
  composer check-platform-reqs &&
  composer audit --locked &&
  vendor/bin/pint --test &&
  vendor/bin/phpstan analyse
"
if ($LASTEXITCODE -ne 0) { throw "Backend static QA/audit failed" }

docker compose run --rm --no-deps -e XDEBUG_MODE=coverage web `
    vendor/bin/pest --coverage --coverage-clover=storage/logs/clover.xml
if ($LASTEXITCODE -ne 0) { throw "Backend Pest suite failed" }

Write-Output "=== [5/6] Frontend QA, Vitest, Build & npm audit ==="
docker compose --profile dev run --rm --no-deps vite sh -c "
  npm ci --no-audit --no-fund &&
  npm run typecheck &&
  npm run lint &&
  npm run format:check &&
  npm run test:coverage &&
  npm run build &&
  npm audit --audit-level=high
"
if ($LASTEXITCODE -ne 0) { throw "Frontend QA failed" }

Write-Output "=== [6/6] Integration Smoke, Persistence, Docs & Playwright E2E ==="
& "$PSScriptRoot\setup-tls.ps1" -NoHostInstall
if ($LASTEXITCODE -ne 0) { throw "TLS certificate generation failed" }
& "$PSScriptRoot\build-docs.ps1" -Force
if ($LASTEXITCODE -ne 0) { throw "Documentation build failed" }
docker compose --profile tools run --rm frontend-build
if ($LASTEXITCODE -ne 0) { throw "frontend-build failed" }
docker compose up -d postgres fixture web worker proxy
if ($LASTEXITCODE -ne 0) { throw "compose up failed" }
& "$PSScriptRoot\verify-docs.ps1"
if ($LASTEXITCODE -ne 0) { throw "verify-docs failed" }
& "$PSScriptRoot\test-persistence.ps1"
if ($LASTEXITCODE -ne 0) { throw "test-persistence failed" }
docker compose --profile e2e run --rm playwright
if ($LASTEXITCODE -ne 0) { throw "Playwright E2E failed" }

Write-Output "=== ALL LOCAL CI CHECKS PASSED ==="
