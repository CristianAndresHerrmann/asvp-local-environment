# Informe de Validación · ASVP I1-04

**Fecha:** 14 de diciembre de 2026  
**Alcance:** Implementación de punta a punta del flujo web de verificación (`I1-02`) sobre el entorno reproducible Docker Compose (`I1-03`), cubriendo el caso `CUP-01` (`I1-01`), entrada manual vs ticket/documento comparables, detección de efecto indebido (`ARS 8.000`), estados parciales/bloqueos, importación de evidencia de suite técnica con verificación estricta de commit, regresión `10/10` de reservas sobre el mismo clasificador central (`RNF-06`), persistencia tras recrear contenedores y pruebas E2E en Playwright.  
**Estado general:** **Validado localmente en Docker Compose sobre las ramas de tarea `feat/i1-04-web-verification`** (previo a PR/merge a `development` y fijación de SHAs definitivos en [manifest/components.json](../../manifest/components.json)).

> [!NOTE]
> **Actualización de integración (15–16/12/2026):** `I1-04` fue integrado en `development` (`backend=88153bbb...`, `frontend=ac883d4a...`) y fijado en [manifest/components.json](../../manifest/components.json). La auditoría posterior a la integración y el cierre del incremento figuran en [I1-05_INFORME.md](I1-05_INFORME.md).

---

## 1. Revisiones y alcance comprobado

- **Rama de trabajo en los 3 repositorios:** `feat/i1-04-web-verification` (creada desde `origin/development`).
- **Commits base previos a los cambios locales de I1-04:**
  - Raíz (`.`): `572e2d11dc2cab824d9ff19f15c90a069c3e0afc`
  - `backend/`: `a929fbc2c5d48568454a7fd21693abdf8661ee09`
  - `frontend/`: `41428ff2e31fd4dbafaff0349d86020502954c10`
- **Distinción entre validación local y CI remota:** Todas las comprobaciones aprobadas abajo se ejecutaron localmente en contenedores Docker (`asvp-php:local`, `asvp-node:local`, `asvp-nginx:local`, `postgres:18.7-trixie`, `mcr.microsoft.com/playwright:v1.65.2-noble`) sobre los archivos en la rama de tarea local. La ejecución remota de GitHub Actions y la actualización de [manifest/components.json](../../manifest/components.json) quedan pendientes hasta abrir y fusionar los PRs a `development`.
- **Gasto externo observado:** **`USD 0.0000`** (`inference_calls = 0`, sin cuentas externas ni servicios pagos; D-07 / RNF-01).

---

## 2. Registro de comprobaciones en Docker

| Comprobación | Comando | Esperado | Observado | Código de salida | Evidencia | Estado |
|---|---|---|---|---|---|---|
| CI local integral (3 repos + seguridad + E2E + persistencia I1-03) | `./scripts/validate-ci.ps1` | Separación Git, manifiesto, `actionlint`, `gitleaks`, `trivy`, Pint/PHPStan/Pest, TS/ESLint/Prettier/Vitest/Build/`npm audit`, `test-persistence.ps1` y Playwright | Todo aprobado (`ALL LOCAL CI CHECKS PASSED`); `test-persistence.ps1` verificó smoke `ok`/`mismatch` tras recrear contenedores | `0` | Salida de `validate-ci.ps1` | `aprobada` |
| Backend estático, tipos y suite Pest | `vendor/bin/pint --test && vendor/bin/phpstan analyse --memory-limit=512M && vendor/bin/pest` (en `web`) | 0 errores de formato/tipos; todas las pruebas unitarias y feature en verde | Pint 70/70 OK; PHPStan Nv.6 0 errores; Pest 16/16 passed (154 assertions) | `0` | `backend/tests/` | `aprobada` |
| Frontend tipos, lint, formato, Vitest y build autónomo | `npm run typecheck && npm run lint && npm run format:check && npm run test:coverage && npm run build` (en `vite`) | TS estricto, ESLint, Prettier, Vitest y build Vite sin Laravel | 6/6 archivos de test Vitest aprobados; `dist/build/manifest.json` generado | `0` | `frontend/src/` | `aprobada` |
| Regresión de Reservas (`C01`–`C10`) sobre el clasificador central | `docker compose exec -T web php artisan asvp:regression:reservas --json` | 10/10 coincidencias con las etiquetas de `experiments/reservas/cases.json` | `10/10 matched` en `274 ms` usando `ObligationClassifier` sin lógica de dominio | `0` | `ReservationRegressionRunner` | `aprobada` |
| Flujo web I1-04 E2E + recreación de contenedores + integridad SHA-256 | `./scripts/verify-i1-04.ps1` | Cupón manual y documental equivalentes (`ARS 9.000`), defecto `ARS 8.000`, importación compatible/incompatible, persistencia sin `-v` | Playwright E2E `1 passed (40.2s)`; 3 corridas verificadas byte-a-byte con `all_valid=True` tras `down && up -d` | `0` | `tests/e2e/tests/coupon-verification.spec.ts` | `aprobada` |

---

## 3. Evidencia de corridas verificadas tras recrear contenedores

Commit evaluado en las corridas de demostración E2E: `a1b2c3d4e5f60718293a4b5c6d7e8f9012345678` (y commit incompatible en reporte de suite: `ffeeddccbbaa99887766554433221100ffeeddcc`).

| ID de corrida | Caso demostrado | Estado ejecución | Veredicto criterio | Evidencias verificadas (`all_valid=true`) |
|---|---|---|---|---|
| `01a2755f-556d-7d1e-8fbc-0805c23961d0` | `CUP-01` entrada **Manual** (`control_ok`, `ARS 9.000`) | `completed` | `passed` | `E1` (`1589e3a1...`, 629B), `E2` (`1fa965c3...`, 474B), `E3` (`af61d337...`, 639B), `E4` (`1bbe2f73...`, 474B) |
| `01a2755f-67dd-70f5-9f15-b9632bfdc66a` | `CUP-01` entrada **Ticket / Documento** (`control_ok`, `ARS 9.000`) | `completed` | `passed` | `E1` (`3627dc36...`, 629B), `E2` (`acb4c06b...`, 474B), `E3` (`67a6919a...`, 639B), `E4` (`34a7218e...`, 474B) |
| `01a2755f-8b70-7d0a-b8b7-4e18cc99fbef` | `CUP-01` **defecto efecto indebido** (`defect_side_effect`, `ARS 8.000`) + suite incompatible (`SUITE-1`) + suite compatible (`SUITE-2`) | `completed` | `failed` (`CUP-01.3=passed`, `CUP-01.4=failed`) | `E1` (`e7b0f3e3...`, 629B), `E2` (`30487824...`, 474B), `E3` (`d09ac69d...`, 639B), `E4` (`d108cc21...`, 474B), `SUITE-1` (`incompatible`), `SUITE-2` (`957ca612...`, 317B, `compatible`) |

---

## 4. Brechas conocidas y continuidad hacia I1-05 / I2

- **Controles de seguridad pendientes (planificados para I2):** `authorization` y `dependencies` quedan registrados en `run_controls` con `coverage_status = not_covered` y visibles en la sección de cobertura del informe.
- **Resolución automática de PR/ramas (I3):** El usuario ingresa o confirma el SHA de 40 caracteres en el alta; no hay integración automática con APIs externas de GitHub/GitLab.
- **Integración de repositorios y CI remota:** Pendiente crear commits en `feat/i1-04-web-verification`, abrir/fusionar PRs a `development` en `backend/` y `frontend/`, actualizar los SHAs resultantes en [manifest/components.json](../../manifest/components.json) y validar los workflows remotos de GitHub Actions.
