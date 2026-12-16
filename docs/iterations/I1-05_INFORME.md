# Informe de Revisión y Cierre · ASVP I1-05

**Fecha de revisión y cierre:** 16 de diciembre de 2026  
**Alcance:** Auditoría independiente de la demostración de Iteración 1 sobre las revisiones integradas en `development` y fijadas en [manifest/components.json](../../manifest/components.json), registro de incidencias y limitaciones de reproducción, análisis de cobertura y brechas por dimensión (funcional, técnica y de seguridad), preparación priorizada de **E6** y **A3 ampliado** para Iteración 2, y estado validado de cierre de `I1-01` a `I1-05`.  
**Veredicto de cierre de I1:** **Cerrado con alcance de I1 cumplido.** El flujo web mínimo reproducible (`CUP-01` manual y por ticket/documento, comparación equivalente, detección de efecto indebido `ARS 8.000`, importación de suite técnica con verificación estricta de commit, exportación de manifiesto y persistencia tras recrear contenedores) opera localmente en Docker con gasto externo **`USD 0.0000`** (`inference_calls = 0`, D-07 / RNF-01).

> [!IMPORTANT]
> **Validación local vs. CI remota:** Todas las comprobaciones de producto e integración de esta revisión se ejecutaron localmente en contenedores Docker sobre la rama de tarea `i1-05-revisar-demo-cierre` (raíz) con los SHAs integrados en `development` de `backend/` y `frontend/`. Las ejecuciones remotas de GitHub Actions de `I1-03` están enlazadas en [PROJECT_STATUS.md](../../PROJECT_STATUS.md); la CI remota de esta rama de cierre se ejecutará al abrir el PR hacia `development`.

---

## 1. Línea de base, commits y entorno evaluado

| Componente | Repositorio / Ruta | Revisión SHA-256 / SHA-1 evaluada | Estado del árbol | Rol en la evaluación |
|---|---|---|---|---|
| Raíz (infraestructura, docs, fixture, E2E) | `asvp-local-environment` (`.`) | Base `646fd29e3d2d0bcc6a8ff52cd7de680fb13d9366` (`origin/development`); cierre en rama `i1-05-revisar-demo-cierre` | Documentación de cierre en rama de tarea | Orquestación Compose, fixture, Playwright, manifiesto y documentación |
| Backend (Laravel 13 + worker + PostgreSQL) | `asvp-backend` (`backend/`) | `88153bbb3b2f060f3c0d9ef0b747b0228d44f385` (fijado en [manifest/components.json](../../manifest/components.json)) | Limpio en `development` | Clasificador `ObligationClassifier`, runner, importador, persistencia y CLI |
| Frontend (React 19 + TS + Inertia 3 + Vite 8) | `asvp-frontend` (`frontend/`) | `ac883d4ac84daccc17bcd78c69a4d4b3cbb26773` (fijado en [manifest/components.json](../../manifest/components.json)) | Limpio en `development` | Pantallas de proyectos, alta de corrida, informe, evidencia y comparación |
| Fixture propio | `fixture/fixture.json` · `fixture/server.mjs` | `fixture_version = 1.1.0`, `data_version = 2026.12.14-i1-04` | Limpio en raíz | Servicio HTTP de cupón (`CUP-01`), reservas (`C01`–`C10`) y smoke técnico |

- **Entorno de ejecución observado:** Host Windows con `Docker version 28.4.0` (`build d8eb465`) y `Docker Compose version v2.39.2-desktop.1`. Contenedores fijados por digest en [TECHNOLOGY_VERSIONS.md](../architecture/TECHNOLOGY_VERSIONS.md): `asvp-php:local` (`php:8.5.13-cli-trixie`), `asvp-node:local` (`node:24.24.0-trixie-slim`), `postgres:18.7-trixie`, `asvp-nginx:local` (`nginxinc/nginx-unprivileged:alpine-slim`), `asvp-docs:local` (`python:3.13.18-alpine3.25` + `pandoc/minimal:3.14`) y `mcr.microsoft.com/playwright:v1.65.2-noble`. Acceso local en `http://127.0.0.1:8888` (`APP_PORT=8888`) y virtual hosts HTTPS `*.local.com`.

---

## 2. Revisión de la demo: casos ejecutados, resultados y evidencia

### 2.1 Trazabilidad de intentos (registro histórico + auditoría post-integración)

1. **Primer registro en rama de desarrollo (14/12/2026, preservado):** Las corridas originales de `I1-04` sobre `feat/i1-04-web-verification` (`01a2755f-556d-7d1e-8fbc-0805c23961d0`, `01a2755f-67dd-70f5-9f15-b9632bfdc66a`, `01a2755f-8b70-7d0a-b8b7-4e18cc99fbef`) permanecen documentadas en [I1-04_INFORME.md](I1-04_INFORME.md).
2. **Auditoría de cierre sobre SHAs integrados en `development` (16/12/2026):** Ejecución limpia de `./scripts/up.ps1 -Compiled` seguida de `./scripts/verify-i1-04.ps1` sobre `backend=88153bbb...` y `frontend=ac883d4a...`. El commit evaluado del software de prueba fue `a1b2c3d4e5f60718293a4b5c6d7e8f9012345678` (y commit incompatible `ffeeddccbbaa99887766554433221100ffeeddcc` para `SUITE-1`).

| ID de corrida | Escenario y origen | Estado / Veredicto | Duración / Bytes / Costo | Evidencias verificadas tras recrear contenedores (`all_valid=true`, HTTP 200) |
|---|---|---|---|---|
| `01a2802f-6441-7d1e-864a-ab68aad20d99` | `CUP-01` **Manual** · `control_ok` (`ARS 9.000`, rev. 1) | `completed` / `passed` (4/4) | `100 ms` · `2216 B` · `USD 0.0000` | `E1` (`301dbb13f193...`, 629B), `E2` (`6efaf718470d...`, 474B), `E3` (`b7b2d4ba621d...`, 639B), `E4` (`440f1ba75f9c...`, 474B) |
| `01a2802f-8256-784d-b171-c9ad79a9bea6` | `CUP-01` **Ticket / Documento** (`I1-01` rev-1) · `control_ok` (`ARS 9.000`, rev. 2) | `completed` / `passed` (4/4) | `49 ms` · `2216 B` · `USD 0.0000` | `E1` (`8cb8baec64d7...`, 629B), `E2` (`35b7a9fdc603...`, 474B), `E3` (`777c4b0fe8fe...`, 639B), `E4` (`2c2ea0ea6fd8...`, 474B) |
| `01a2802f-affe-7f2f-a589-28a56dfcd140` | `CUP-01` **Manual** · `defect_side_effect` (`ARS 8.000`, rev. 3) + `SUITE-1` + `SUITE-2` | `completed` / `failed` (`CUP-01.3=passed`, `CUP-01.4=failed`) | `42 ms` · `2850 B` · `USD 0.0000` | `E1` (`907591a6f3fb...`, 629B), `E2` (`774a3359f7d2...`, 474B), `E3` (`eccdbe93df41...`, 639B), `E4` (`fd2e5cb0b09a...`, 474B), `SUITE-1` (`a824a1f88909...`, 317B, `incompatible`), `SUITE-2` (`957ca61216cc...`, 317B, `compatible`) |

Comandos de verificación ejecutados tras `docker compose down && up -d` (sin `-v`):
```powershell
docker compose exec -T web php artisan asvp:verify:run-integrity <run_id> --json
```
Los tres UUID devolvieron `all_valid=true` y HTTP `200` en `/runs/<run_id>` y `/runs/<run_id>/manifest`. En `/projects/{id}/compare`, las dos corridas `control_ok` (manual vs. ticket/documento) mostraron equivalencia semántica (`Veredictos y observaciones equivalentes`) conservando cada una su propia procedencia.

### 2.2 Pruebas de la plataforma ASVP vs. resultados del software evaluado

Se distinguen explícitamente los controles de calidad/seguridad de **la plataforma ASVP** de las evaluaciones emitidas sobre **el software evaluado (fixtures propios)**:

#### A. Comprobaciones sobre la plataforma ASVP (16/12/2026)

| Comprobación | Comando / Alcance | Resultado observado | Estado / Notas |
|---|---|---|---|
| Manifiesto y separación Git | `./scripts/validate-manifest.ps1 -Strict` + `git ls-files backend frontend` | `backend=88153bbb...`, `frontend=ac883d4a...`, 0 gitlinks/hijos en raíz | `Aprobado` |
| Linters CI y secretos | `actionlint` + `gitleaks` en raíz, `backend/` y `frontend/` | 0 errores de workflow; 0 leaks (`18.96 MB`, `16.49 MB`, `1.14 MB`) | `Aprobado` |
| Trivy config (`docker/`, `compose.yaml`) | `aquasec/trivy:0.77.0 config --exit-code 1 --severity HIGH,CRITICAL` | 0 misconfigurations en los 4 Dockerfiles y `compose.yaml` | `Aprobado` |
| Trivy images (1.er intento vs. post-rebuild) | `trivy image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed` | **1.er intento (caché):** `asvp-php:local` falló por `CVE-2026-150246` (`login.defs`/`passwd`). **2.do intento (tras `build --no-cache`):** `asvp-php:local`, `asvp-node:local` (con `.trivyignore`), `asvp-nginx:local` y `asvp-docs:local` aprobaron con 0 HIGH/CRITICAL con fix | `Aprobado tras rebuild` (ver `INC-03`) |
| Backend estático y auditoría | `composer validate --strict`, `check-platform-reqs`, `audit --locked`, `pint --test`, `phpstan analyse --memory-limit=512M` | `composer audit` exit `0` (3 avisos medium/low `symfony/routing` publicados `2026-12-16`: `CVE-2026-149620`, `CVE-2026-149619`, `CVE-2026-149621`); Pint `70 files PASS`; PHPStan Nv.6 `0 errors` (34 archivos) | `Aprobado` (ver `INC-04` por CRLF en `validate-ci.ps1`) |
| Backend suite Pest + cobertura | `XDEBUG_MODE=coverage vendor/bin/pest --coverage --coverage-clover=storage/logs/clover.xml` | `16 passed (154 assertions)` en `17.65s`; cobertura total `76.7 %` (`ObligationClassifier` `85.0 %`, `CouponSequentialRunner` `91.4 %`, `ReservationRegressionRunner` `96.7 %`) | `Aprobado` |
| Frontend tipos, lint, Vitest, build y audit | `tsc --noEmit`, `eslint .`, `prettier --check`, `vitest run --coverage`, `vite build`, `npm audit --audit-level=high` | TypeScript `0` errores; ESLint `0` errores; **Prettier falló en 12 archivos por fin de línea CRLF del checkout Windows**; Vitest `6/6 passed` (`50.35 %` stmts); build `590 modules` en `4.31s`; `npm audit` `0 vulnerabilities` | `Aprobado con incidencia CRLF` (ver `INC-04`) |
| Docs, TLS, persistencia smoke y E2E | `verify-docs.ps1`, `test-persistence.ps1`, `docker compose --profile e2e run --rm playwright` | `verify-docs.ps1` `12/12` rutas `200` + TLS/301 OK; `test-persistence.ps1` smoke `01a2803f-0154...` (`passed`) y `01a2803f-1391...` (`failed`) íntegros tras recrear contenedores; Playwright `2 passed (41.5s)` (`smoke.spec.ts` `13.1s` + `coupon-verification.spec.ts` `38.0s`) | `Aprobado` |

#### B. Resultados sobre el software evaluado (fixtures propios)

- **Cupón (`CUP-01`, `coupon-verification.spec.ts` + `verify-i1-04.ps1`):** `control_ok` manual y documental aprobaron `4/4` obligaciones (`ARS 9.000`); `defect_side_effect` aprobó `CUP-01.1..CUP-01.3` y detectó el fallo de `CUP-01.4` (`ARS 8.000`).
- **Regresión de reservas (`C01`–`C10`, `asvp:regression:reservas --json`):** **`10/10 matched`** en `156 ms` (y `243 ms` dentro de `verify-i1-04.ps1`) usando `ObligationClassifier` sin editar la lógica central de clasificación (`RNF-06`).

---

## 3. Matriz de aceptación por obligación (Iteración 1)

> [!NOTE]
> Cuando el software evaluado contiene un defecto sembrado (`defect_side_effect`, `C03`, `C06`), el **criterio del fixture falla** y el **caso de aceptación de ASVP aprueba** porque la plataforma detecta y localiza exactamente la obligación incumplida.

| Obligación / Control | Caso | Esperado | Observado | Veredicto | Evidencia |
|---|---|---|---|---|---|
| `CUP-01.1`..`CUP-01.4` | `CUP-01` Manual (`control_ok`) | Aceptado, `ARS 9.000`, rechazado, `ARS 9.000` | Coincide 4/4 (`ARS 9.000`) | **Aprobado** | `01a2802f-6441...` (`E1`–`E4`) |
| `CUP-01.1`..`CUP-01.4` + comparación | `CUP-01` Documento (`control_ok`) vs. Manual | Mismos veredictos/observaciones con procedencia distinta | `passed` 4/4; banner `Veredictos y observaciones equivalentes`; fuente `Ticket / Documento` | **Aprobado** | `01a2802f-8256...` (`E1`–`E4`), `/projects/{id}/compare` |
| `CUP-01.1`..`CUP-01.3` | `CUP-01` (`defect_side_effect`) | 1.er uso aceptado, `ARS 9.000`, 2.do uso rechazado | 1.er uso aceptado, `ARS 9.000`, 2.do uso rechazado | **Aprobado** | `01a2802f-affe...` (`E1`–`E3`) |
| `CUP-01.4` | `CUP-01` (`defect_side_effect`) | Conservar `ARS 9.000` tras rechazo | `ARS 8.000` (efecto lateral detectado) | **Fallido** (defecto detectado) | `01a2802f-affe...` (`E2` y `E4`, `fd2e5cb0b09a...`) |
| `technical_suite` (SHA ajeno) | Importación de reporte con `commit_sha` distinto | Identificar discrepancia; cobertura pendiente (`0` cobertura) | `Commit incompatible` (`SUITE-1`); `coverage_status=not_covered` | **No cubierto** (atribución rechazada) | `01a2802f-affe...` (`SUITE-1`, `a824a1f88909...`) |
| `technical_suite` (SHA exacto) | Importación de reporte con `commit_sha` coincidente | Vincular suite (`covered`) sin ocultar fallo funcional | `Commit compatible` (`SUITE-2`); `technical_suite=covered`, `CUP-01=failed` | **Aprobado** (suite vinculada) | `01a2802f-affe...` (`SUITE-2`, `957ca61216cc...`) |
| `authorization` | Control de seguridad planificado en I1 | Visible como pendiente/no cubierto sin prueba | `coverage_status=not_covered`, `control_verdict=pending` en web y manifiesto | **No cubierto** (planificado I2) | Manifiestos de `01a2802f-*` |
| `dependencies` | Análisis de dependencias planificado en I1 | Visible como pendiente/no cubierto sin prueba | `coverage_status=not_covered`, `control_verdict=pending` en web y manifiesto | **No cubierto** (planificado I2) | Manifiestos de `01a2802f-*` |
| Regresión Reservas `C01`–`C10` | `asvp:regression:reservas --json` | 10/10 coinciden con `experiments/reservas/cases.json` | `10/10 matched` (`passed`, `failed`, `inconclusive`, `blocked`, `not_covered`) | **Aprobado** | Salida CLI `156 ms` / `243 ms` |
| Variantes abstención/bloqueo `CUP-01` | `missing_final_read`, `unavailable`, `first_apply_rejected`, borrador sin confirmar | `inconclusive`, `blocked`, bloqueo dependientes y bloqueo de lanzamiento | Validados en Pest (`Http::fake`) en `VerificationFlowTest`; aún sin caso E2E contra `fixture` vivo | **Aprobado (unit/feature)** / **Brecha E2E** | `backend/tests/Feature/VerificationFlowTest.php` (Pest `16/16`) |

---

## 4. Incidencias y limitaciones que afectan la reproducción

| ID | Incidencia / Limitación observada | Impacto en reproducción / operación | Mitigación actual y acción sugerida |
|---|---|---|---|
| **INC-01** | Exclusión de puertos TCP `8080-8179` por Hyper-V/WinNAT en Windows. | Impide publicar `web` directamente en `8080` en el host. | `.env.example` fija `APP_PORT=8888` (`127.0.0.1:8888`) y `proxy` expone HTTPS en `443`. Documentado en [README.md](../../README.md). |
| **INC-02** | `setup-tls.ps1` requiere PowerShell con elevación (Administrador) para instalar la CA raíz y entradas en `hosts`. | En terminales sin elevación o CI Linux no pueden usarse los dominios `*.local.com` sin `--resolve`. | Usar `./scripts/setup-tls.ps1 -NoHostInstall` y `http://127.0.0.1:8888` para app/E2E o `curl --resolve` (como hace `verify-docs.ps1`). |
| **INC-03** | Deriva de imágenes locales en caché + excepción temporal `.trivyignore` + nuevos avisos `symfony/routing`. | `asvp-php:local` en caché falló Trivy por `CVE-2026-150246` (`1:4.17.4-2+deb13u1` -> `1:4.17.5-0+deb13u1`) hasta reconstruir con `--no-cache`. [.trivyignore](../../.trivyignore) exime 22 CVEs `HIGH` en `tar@7.5.22` de `npm` global hasta **`2027-01-10`**. `composer audit --locked` reportó 3 avisos `medium`/`low` en `symfony/routing` el `16/12/2026`. | Reconstruir imágenes con `--no-cache` periódicamente; retirar `.trivyignore` antes de `2027-01-10` cuando `npm` incorpore `tar >= 8.0.2`; actualizar `symfony/routing` en `I2-04`/mantenimiento. |
| **INC-04** | Fin de línea CRLF en checkout Windows afecta `validate-ci.ps1` y Prettier en `frontend/`. | `validate-ci.ps1` (líneas 64–70) falla en `sh -c "..."` por `\r`; `npm run format:check` falla en 12 archivos de `frontend/` si `core.autocrlf=true` convirtió LF a CRLF. (En CI Linux con LF nativo no ocurre). | Ejecutar pasos de backend en una línea o normalizar CRLF en `validate-ci.ps1`; configurar `.gitattributes` con `* text=auto eol=lf` en raíz y componentes antes de I2. |
| **INC-05** | Brecha en `.github/workflows/ci.yml` respecto de `verify-i1-04.ps1` y regresión de reservas. | La CI remota corre `test-persistence.ps1` y Playwright (que incluye `coupon-verification.spec.ts`), pero no ejecuta `asvp:regression:reservas --json` ni verifica `VerificationRun` tras recrear contenedores. | Incorporar `asvp:regression:reservas --json` y verificación post-recreación de `VerificationRun` en `.github/workflows/ci.yml` al abrir I2. |
| **INC-06** | Estado en memoria del fixture (`MAX_SCENARIOS = 500`) y entrada manual de `commit_sha` / `fixture_variant`. | Los escenarios del fixture se pierden al reiniciar `fixture`; no hay validación criptográfica entre el `commit_sha` tipeado y un checkout Git externo del software evaluado. | Aceptado para I1; en I2 la suite técnica real y el lockfile provienen de artefactos versionados, y en I3 se evaluarán conectores automáticos de PR/repositorio. |
| **INC-07** | Variantes de abstención/bloqueo (`missing_final_read`, `unavailable`, `first_apply_rejected`, borrador) sin caso E2E en Playwright contra `fixture` vivo. | El comportamiento extremo-a-extremo web de estas variantes depende de pruebas Pest con `Http::fake` y pruebas unitarias Vitest/RTL. | Agregar casos E2E de abstención y bloqueo en `tests/e2e/` dentro de `I2-01` / `I2-02`. |
| **INC-08** | Sin redacción determinística de secretos en artefactos (`RNF-03`) ni medición de 5 rondas limpias / tiempo manual para cupones (`RNF-02`, `S-02`). | `EvidenceArtifactStore` guarda JSON sin enmascarar credenciales; la estabilidad de 5 rondas y la comparación contra revisión manual aún no se midieron fuera de `reservas` (`I0`). | Implementar saneamiento de secretos en `I2-05` y ejecutar las 5 rondas limpias + línea base manual en `I2-06`. |

---

## 5. Alcance comprobado, brechas y verificación futura por dimensión

| Dimensión | Qué se ejercitó en I1 | Qué falta (brechas) | Qué prueba permitirá verificarlo (I2) |
|---|---|---|---|
| **Funcional** | Flujo web completo (`Projects/Index`, `Show`, `Runs/Create`, `Runs/Show`, `Projects/Compare`), entrada manual vs. ticket/documento (`CUP-01`), detección de `ARS 8.000` (`CUP-01.4`), clasificador agnóstico (`ObligationClassifier`) y regresión `10/10` de reservas (`RF-01` a `RF-05`, `RNF-06`). | Variantes de abstención/bloqueo en E2E vivo; comparación de reintentos al cambiar el criterio (`RF-06`); medición de tiempo de autoría frente a revisión manual (`S-02`) y usabilidad de reproducción por terceros (`S-03`). | **A3 ampliado Casos A, B y F** (`I2-01`, `I2-02`, `I2-06`): 5 rondas limpias desde cero con reinicio de estado, reproducción tras cambio de criterio y comparación contra revisión manual. |
| **Técnica** | Importación de reporte JSON de suite técnica con verificación estricta de `commit_sha` (`SUITE-1` incompatible / `SUITE-2` compatible), persistencia PostgreSQL + volumen `evidence`, integridad SHA-256 post-recreación y exportación `/runs/{id}/manifest` (`RF-04`, `RF-08`, `RNF-02`, `RNF-04`, `RNF-05`). | Ejecución real de una suite técnica del fixture en contenedor (`I2-02`) en lugar de JSON prearmado; verificación de `asvp:regression:reservas` en CI remota; atributos de calidad configurables (`RF-11`). | **I2-02** y **E6** (**A3 Caso B y E**): ejecutar suite real del fixture en contenedor junto con `CUP-01`, comprobar que una suite verde no oculta `CUP-01.4` fallido y aislar reportes de otro SHA. |
| **Seguridad** | **Cadena de suministro de ASVP:** `gitleaks`, `trivy config/image`, `composer audit`, `npm audit`, digests SHA-256 y acciones fijadas por SHA. **Software evaluado:** estructura de controles `authorization` y `dependencies` visibles en informe y manifiesto con estado `not_covered` / `pending`. | Controles ejecutables de **autorización** (`RF-10`: roles supervisor/usuario ordinario y conservación en rechazo) y **análisis de dependencias** (`RF-10`: lockfile afectado vs. corregido con versión, aviso y estado de aplicabilidad); redacción determinística de secretos en artefactos (`RNF-03`); seguimiento de `.trivyignore` (`exp:2027-01-10`). | **E6** y **A3 Casos C, D y E** (`I2-03`, `I2-04`, `I2-05`): matriz `supervisor`/`usuario ordinario` con variante de rechazo que muta estado; dos lockfiles tratados como dato (afectado vs. corregido) + caso bloqueado por fuente inaccesible; prueba de redacción de credenciales ficticias. |

---

## 6. Preparación para I2 · Priorización de E6 y A3 ampliado

### 6.1 Línea de base congelada para `I2-01`

- **Manifiesto de entrada:** [manifest/components.json](../../manifest/components.json) (`backend=88153bbb3b2f060f3c0d9ef0b747b0228d44f385`, `frontend=ac883d4ac84daccc17bcd78c69a4d4b3cbb26773`).
- **Oráculos y corpus base:** [I1-01_PLAN_DE_VERIFICACION.md](I1-01_PLAN_DE_VERIFICACION.md) (`CUP-01`), [BENCHMARKS.md](../quality/BENCHMARKS.md) (`A3`), [EXPERIMENTS.md](../discovery/EXPERIMENTS.md#e6) (`E6`) y [experiments/reservas/cases.json](../../experiments/reservas/cases.json) (`C01`–`C10`).
- **Plan de destino:** [I2_PLAN_DEL_INCREMENTO.md](I2_PLAN_DEL_INCREMENTO.md).

### 6.2 Controles técnicos y de seguridad priorizados para I2

1. **Prioridad 1 · `I2-01` (Protocolo y manifiesto congelado):** Fijar inventario de obligaciones, variantes, estado inicial y etiquetas esperadas en el coordinador para los dos dominios (`reservas`, `cupones`) más los nuevos controles (`suite`, `autorización`, `dependencias`).
2. **Prioridad 2 · `I2-02` (Suite ejecutable + reintento secuencial — A3 Caso B / E6):** Ejecutar una suite real del fixture dentro de contenedor, emitir reporte con revisión/comando/resultados y validar que una suite aprobada coexista con `CUP-01.4` fallido (`ARS 8.000`). Integrar también `asvp:regression:reservas` y variantes E2E de abstención/bloqueo en CI.
3. **Prioridad 3 · `I2-03` (Control ejecutable de autorización — A3 Caso C / E6):** Implementar operación sobre recurso ficticio con roles `supervisor` (permitido, muta recurso) y `usuario ordinario` (rechazado, conserva estado), más variante controlada donde el rechazo modifica igualmente el recurso.
4. **Prioridad 4 · `I2-04` (Análisis de dependencias controlado — A3 Caso D / E6):** Preparar dos revisiones de un lockfile ficticio tratadas como dato (una afectada por aviso público y otra corregida), fijar herramienta y fecha/versión de la base de avisos, conservar el estado de aplicabilidad (`pendiente de revisión` / `revisada`) y probar el bloqueo cuando la fuente no esté disponible. Resolver antes de `2027-01-10` la excepción de `.trivyignore` y los avisos de `symfony/routing`.
5. **Prioridad 5 · `I2-05` (Consolidación del informe E6 y redacción `RNF-03` — A3 Casos E y F):** Reunir en un único informe por proyecto y SHA la suite aprobada, el incumplimiento funcional o de permisos y el aviso de dependencia pendiente, manteniendo el aislamiento de reportes de otro SHA y añadiendo redacción determinística de credenciales ficticias en artefactos.
6. **Prioridad 6 · `I2-06` (Evaluación ampliada de A3 y decisión de salida):** Ejecutar las 5 rondas limpias de los casos `A`–`F` desde checkout limpio, calcular TP/FN/FP/TN y cobertura por dimensión, contrastar contra revisión manual (`S-02`), registrar duración/bytes/gasto externo (`USD 0.0000`) y emitir el acta de decisión del MVP candidato.

---

## 7. Estado de cierre de las tareas de Iteración 1

| Tarea | Estado validado | Evidencia principal | Observaciones / Pendientes |
|---|---|---|---|
| **I1-01** · Plan de verificación del cupón | **Completada** (validada en diseño y ejercitada en demo) | [I1-01_PLAN_DE_VERIFICACION.md](I1-01_PLAN_DE_VERIFICACION.md) | Escenarios `CUP-01` ejercitados en `I1-04` e `I1-05`. |
| **I1-02** · Flujo web y recorrido de pantallas | **Completada** (validada en diseño e implementada) | [I1-02_FLUJO_DE_VERIFICACION.md](I1-02_FLUJO_DE_VERIFICACION.md) | Implementada en Laravel/Inertia/React (`backend=88153bb`, `frontend=ac883d4`). |
| **I1-03** · Entorno Docker reproducible y CI | **Completada** (validada local y en CI remota) | [I1-03_INFORME.md](I1-03_INFORME.md) · [PROJECT_STATUS.md](../../PROJECT_STATUS.md) | 3 workflows remotos en verde; excepción `.trivyignore` vigente hasta `2027-01-10`. |
| **I1-04** · Implementación de punta a punta | **Completada** (integrada en `development`, fijada en manifiesto y re-validada) | [I1-04_INFORME.md](I1-04_INFORME.md) · [manifest/components.json](../../manifest/components.json) | Re-validada sobre SHAs integrados en esta revisión (`verify-i1-04.ps1`, Pest `16/16`, Vitest `6/6`, Playwright `2/2`, regresión `10/10`). |
| **I1-05** · Revisión de la demo y cierre de I1 | **Completada en rama de tarea** (`i1-05-revisar-demo-cierre`) | [I1-05_INFORME.md](I1-05_INFORME.md) | Pendiente únicamente abrir y fusionar el PR documental a `development` en el repo raíz. |
