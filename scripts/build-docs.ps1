[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Push-Location $repoRoot
try {
    $revision = "0" * 40
    $isDirty = $false

    if (Test-Path ".git") {
        $headSha = (git rev-parse HEAD 2>$null)
        if ($LASTEXITCODE -eq 0 -and $headSha -and $headSha.Trim() -match '^[0-9a-f]{40}$') {
            $revision = $headSha.Trim()
        } else {
            Write-Warning "[docs] No se pudo resolver git rev-parse HEAD; se marcará como vista local sin historial."
            $isDirty = $true
        }

        if (-not $isDirty) {
            $sourcePaths = [System.Collections.Generic.List[string]]@(
                "PROJECT_STATUS.md",
                "README.md",
                "docs",
                "scripts/build-docs.py",
                "experiments/reservas",
                ".trivyignore",
                "docker/php/Dockerfile",
                "manifest"
            )
            $pagesJsonPath = Join-Path $repoRoot "docs\publishing\pages.json"
            if (Test-Path $pagesJsonPath) {
                $groups = Get-Content $pagesJsonPath -Raw | ConvertFrom-Json
                foreach ($groupProp in $groups.PSObject.Properties) {
                    foreach ($pageProp in $groupProp.Value.PSObject.Properties) {
                        $src = [string]$pageProp.Value
                        if ($src -and -not $sourcePaths.Contains($src)) {
                            $sourcePaths.Add($src)
                        }
                    }
                }
            }

            $gitStatus = git status --porcelain -- @sourcePaths 2>$null
            if ($LASTEXITCODE -ne 0 -or ($gitStatus -and ($gitStatus | Out-String).Trim().Length -gt 0)) {
                $isDirty = $true
            }
        }
    } else {
        Write-Warning "[docs] Directorio .git no encontrado; se marcará la documentación como vista local."
        $isDirty = $true
    }

    docker image inspect asvp-docs:local 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Output "[docs] Construyendo imagen asvp-docs:local..."
        docker compose --profile tools build docs-builder
        if ($LASTEXITCODE -ne 0) {
            throw "Falló la construcción de la imagen docs-builder (exit $LASTEXITCODE)."
        }
    }

    $builderArgs = @("--revision", $revision)
    if ($isDirty) {
        $builderArgs += "--dirty"
    }
    if ($Force) {
        $builderArgs += "--force"
    }

    docker compose --profile tools run --rm docs-builder @builderArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Falló la generación de documentación (exit $LASTEXITCODE)."
    }
}
finally {
    Pop-Location
}
