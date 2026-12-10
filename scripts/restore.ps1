[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupDir,
    [string]$TargetDb = "",
    [string]$TargetEvidenceVolume = ""
)

$ErrorActionPreference = "Stop"

$absBackup = (Resolve-Path $BackupDir).Path
$dumpFile = Join-Path $absBackup "postgres.dump"
$evFile = Join-Path $absBackup "evidence.tar.gz"
$sumsFile = Join-Path $absBackup "SHA256SUMS"

if (-not (Test-Path $dumpFile) -or -not (Test-Path $evFile)) {
    throw "Backup files missing in $absBackup"
}

if (Test-Path $sumsFile) {
    $lines = Get-Content $sumsFile
    foreach ($line in $lines) {
        if ($line -match '^([0-9a-f]{64})\s+(.+)$') {
            $expected = $matches[1]
            $file = Join-Path $absBackup $matches[2].Trim()
            $actual = (Get-FileHash -Algorithm SHA256 $file).Hash.ToLowerInvariant()
            if ($actual -ne $expected) {
                throw "Checksum mismatch for $($matches[2]): expected $expected, got $actual"
            }
        }
    }
    Write-Output "[restore] Checksums verified."
}

$dbName = if ($TargetDb) { $TargetDb } elseif ($env:DB_DATABASE) { $env:DB_DATABASE } else { "asvp_dev" }
$pgUser = if ($env:POSTGRES_ADMIN_USER) { $env:POSTGRES_ADMIN_USER } else { "postgres" }

Write-Output "[restore] Restoring PostgreSQL dump into '$dbName'..."
docker compose cp $dumpFile postgres:/tmp/asvp_restore.dump
if ($LASTEXITCODE -ne 0) { throw "docker compose cp dump failed" }
docker compose exec -T postgres pg_restore -U $pgUser -d $dbName --clean --if-exists --no-owner --no-privileges /tmp/asvp_restore.dump
$restoreRc = $LASTEXITCODE
docker compose exec -T postgres rm -f /tmp/asvp_restore.dump | Out-Null
if ($restoreRc -ne 0) { throw "pg_restore failed" }

if (-not $TargetEvidenceVolume) {
    $TargetEvidenceVolume = (docker volume ls -q --filter "label=com.docker.compose.project=asvp" --filter "label=com.docker.compose.volume=asvp_evidence_data" | Select-Object -First 1)
    if (-not $TargetEvidenceVolume) { $TargetEvidenceVolume = "asvp_asvp_evidence_data" }
}

Write-Output "[restore] Restoring evidence archive into volume '$TargetEvidenceVolume'..."
docker volume create $TargetEvidenceVolume | Out-Null
docker run --rm `
    -v "${TargetEvidenceVolume}:/target" `
    -v "${absBackup}:/backup:ro" `
    postgres:18.7-trixie@sha256:64c8b0d31e4ab6ea665e8426ea406a94bf52de3c05b3a4a8bf713704eefa9328 `
    sh -c "rm -rf /target/* && tar -xzf /backup/evidence.tar.gz -C /target"
if ($LASTEXITCODE -ne 0) { throw "evidence restore failed" }

Write-Output "[restore] Restore completed."
