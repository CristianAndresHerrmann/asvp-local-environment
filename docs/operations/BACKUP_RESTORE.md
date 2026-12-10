# Procedimiento de Backup y Restauración

ASVP persiste su estado en dos volúmenes nombrados de Docker Compose:
- **`asvp_pg_data`** (montado en `/var/lib/postgresql`, `PGDATA=/var/lib/postgresql/18/docker` en PostgreSQL 18.7).
- **`asvp_evidence_data`** (montado en `/var/www/html/storage/app/evidence`, compartido por `web` y `worker`).

## Realizar un backup

```powershell
./scripts/backup.ps1
# O especificando carpeta destino:
./scripts/backup.ps1 -OutputDir .\backups\manual-20261210
```

El script genera:
1. `postgres.dump`: volcado en formato custom (`pg_dump -Fc`) de la base `asvp_dev`.
2. `evidence.tar.gz`: archivo comprimido del contenido íntegro del volumen de evidencias.
3. `SHA256SUMS`: huellas SHA-256 de ambos artefactos.

> [!CAUTION]
> La carpeta `backups/` está excluida de Git en `.gitignore`. No subas volcados de base de datos ni evidencias al repositorio.

## Restaurar desde un backup

```powershell
./scripts/restore.ps1 -BackupDir .\backups\20261210-120000
```

Qué hace `restore.ps1`:
1. Verifica `SHA256SUMS` antes de tocar la base o el volumen; si un hash no coincide, aborta.
2. Restaura `postgres.dump` con `pg_restore --clean --if-exists --no-owner --no-privileges`.
3. Restaura `evidence.tar.gz` en el volumen de evidencias (por defecto el volumen `asvp_evidence_data` del proyecto `asvp`, o el indicado por `-TargetDb` y `-TargetEvidenceVolume`).

## Verificación posterior a la restauración

```powershell
docker compose exec -T web php artisan asvp:smoke:verify <RUN_ID>
```

Debe devolver `exists=true` y `hash_ok=true` con el mismo `sha256` registrado originalmente.
