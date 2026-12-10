# Informe de Validación · ASVP I1-03

**Fecha:** 10 de diciembre de 2026  
**Alcance:** Inicialización de los 3 repositorios locales, entorno reproducible Docker Compose según D-05, integración Laravel 13 + Inertia 3 + React 19 + Vite 8 + PostgreSQL 18, smoke técnico con worker y persistencia tras recreación de contenedores, calidad/seguridad y preparación de CI.  
**Estado general:** **Validado localmente en la PC del responsable** (con excepción temporal autorizada el 10/12/2026 en [.trivyignore](../../.trivyignore) hasta `2027-01-10` para `tar@7.5.22` dentro de `npm` global de `asvp-node:local`). La ejecución remota en GitHub Actions queda **no ejecutada** hasta el primer push. **I1-04** e **I1-05** permanecen pendientes.

---

## 1. Declaraciones de alcance y entorno

- **Validación local vs CI remota:** Todas las comprobaciones aprobadas abajo se ejecutaron en la PC Windows del responsable (`Docker 28.4.0`, `Docker Compose v2.39.2-desktop.1`). Los workflows de GitHub Actions fueron validados sintácticamente con `actionlint` localmente; la validación remota posterior al primer push está enlazada en el [estado del proyecto](../../PROJECT_STATUS.md).
- **Repositorio temporal del fixture:** Como los repositorios del responsable no tienen primer commit ni remotos (y no se crearon commits en ellos), el smoke técnico usó un repositorio Git temporal en `%TEMP%` con commit real `381f512ff7fbd0ba05ad78fbdfd68641e534f2f9`. La prueba de checkout limpio y ensamblado por manifiesto usó repositorios bare temporales aislados en `%TEMP%`.
- **Separación de estado técnico vs cumplimiento del criterio:** El smoke `ok` produjo `execution_status=completed` y `criterion_verdict=passed`; el smoke `mismatch` produjo `execution_status=completed` y `criterion_verdict=failed`, acreditando que la finalización técnica del job es independiente del veredicto funcional/criterio.
- **Puerto en Windows:** Hyper-V/WinNAT excluye el rango TCP `8080-8179` en este host; se configuró `APP_PORT=8888` en loopback (`127.0.0.1:8888`).

---

## 2. Registro de comprobaciones

| Comprobación | Comando | Revisión / Entorno | Esperado | Observado | Código de salida | Evidencia | Estado |
|---|---|---|---|---|---|---|---|
| Separación de 3 repos Git | `git status --short` / `git ls-files -s backend frontend` | Raíz + `backend/` + `frontend/` (0 commits) | Sin archivos hijos ni gitlinks `160000` en raíz | Raíz limpia; `backend` y `frontend` independientes | `0` | Salida de `git ls-files` | `aprobada` |
| Validación Compose y manifiesto | `docker compose config --quiet` + `./scripts/validate-manifest.ps1` | Raíz (`compose.yaml`, `manifest/components.json`) | Sintaxis válida; rechazo de refs flotantes en modo estricto | Válido; ref `main` rechazada en prueba estricta | `0` | `scripts/test-clean-bootstrap.ps1` | `aprobada` |
| Backend Composer & plataforma | `composer validate --strict && composer check-platform-reqs && composer audit --locked` | Contenedor `asvp-php:local` (PHP `8.5.13`, Composer `2.11.4`) | Lock válido, extensiones OK, 0 advisories | 131 paquetes instalados; 0 advisories | `0` | `backend/composer.lock` | `aprobada` |
| Backend calidad y pruebas | `pint --test && phpstan analyse && XDEBUG_MODE=coverage pest --coverage` | `asvp-php:local` + PostgreSQL `18.7` (`asvp_test`) | 0 errores formato/tipos; suite verde + cobertura | Pint 39/39 OK; PHPStan Nv.6 0 errores; Pest 7/7 (54 assertions) + `clover.xml` | `0` | `backend/storage/logs/clover.xml` | `aprobada` |
| Frontend calidad, build y audit | `npm ci && typecheck && lint && format:check && test:coverage && build && npm audit` | Contenedor `asvp-node:local` (Node `24.24.0`, npm `11.21.3`, sin Laravel) | TS estricto, ESLint, Prettier, Vitest, build y 0 high/crit | 3/3 tests (83.33% stmts), `dist/build/manifest.json`, 0 vulns | `0` | `frontend/package-lock.json` | `aprobada` |
| Modo compilado y HMR | `frontend-build` + perfil `dev` (`vite`) + `Invoke-WebRequest` | `http://127.0.0.1:8888` y `:5173` | Compilado sin `@vite/client`; HMR sirve cambio vivo y borra `hot` al parar | Compilado HTTP 200 (`/build/assets/`); HMR sirvió cambio en `Home.tsx` y limpió `hot` | `0` | Logs de verificación HMR | `aprobada` |
| Smoke técnico (`ok` y `mismatch`) + persistencia | `./scripts/test-persistence.ps1` (`down` sin `-v` + `up -d` + `asvp:smoke:verify`) | Fixture SHA `381f512ff7fbd0ba05ad78fbdfd68641e534f2f9` | `ok`: `completed`/`passed`; `mismatch`: `completed`/`failed`; bytes idénticos tras recrear | `01a25e27-81e9...` (`577B`, `c5cefa99...`) y `01a25e27-8a09...` (`595B`, `20ecedfc...`) verificados tras recrear y vía HTTP 200 | `0` | Disco `evidence` + PostgreSQL `asvp_dev` | `aprobada` |
| Playwright E2E (assets compilados) | `docker compose --profile e2e run --rm playwright` + `npm audit` | `mcr.microsoft.com/playwright:v1.65.2-noble` contra `http://web:8080` | Navegación `/` → `/smoke-runs` → `/smoke-runs/{id}` e integridad OK; 0 vulns | 1/1 test pasó en 5.0s; `npm audit` 0 vulns | `0` | `tests/e2e/test-results/junit.xml` | `aprobada` |
| Linters CI y secretos | `actionlint` y `gitleaks detect --no-git` en los 3 repos | `rhysd/actionlint:1.7.12`, `zricethezav/gitleaks:v8.30.1` | 0 errores de workflow; 0 secretos | 0 errores y 0 leaks en raíz, `backend` y `frontend` | `0` | Salida de contenedores | `aprobada` |
| Trivy config (`docker/`, `compose.yaml`) | `trivy config --exit-code 1 --severity HIGH,CRITICAL` | `aquasec/trivy:0.77.0` | 0 misconfigurations HIGH/CRITICAL | 0 misconfigurations (`DS-0002` corregido con `USER`) | `0` | Salida de Trivy config | `aprobada` |
| Trivy image (`asvp-php:local`) | `trivy image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed asvp-php:local` | Imagen construida `asvp-php:local` | 0 HIGH/CRITICAL con fix | 0 HIGH/CRITICAL con fix (112 unfixed Debian, 772 Med/Low) | `0` | `artifacts/trivy-asvp-php_local.json` | `aprobada` |
| Trivy image (`asvp-node:local`) | `trivy image --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed --ignorefile /work/.trivyignore asvp-node:local` | Imagen construida `asvp-node:local` | 0 HIGH/CRITICAL con fix (con excepción autorizada `exp:2027-01-10` para 22 HIGH en `tar@7.5.22` dentro de `npm` global) | 0 Debian HIGH/CRIT; 22 HIGH de `npm/tar@7.5.22` cubiertos por `.trivyignore` | `0` | [.trivyignore](../../.trivyignore) | `aprobada` |
| Ensamblado por manifiesto y checkout limpio | `./scripts/test-clean-bootstrap.ps1` | Repos bare temporales en `%TEMP%` + proyecto Compose aislado | Rechaza `main`, ensambla SHAs, migra, compila, ejecuta smoke y limpia solo lo temporal | Run `01a25e5f-1160...` creado y verificado; recursos principales intactos | `0` | Salida `test-clean-bootstrap.ps1` | `aprobada` |
| Backup y restauración aislada | `./scripts/backup.ps1` + `./scripts/restore.ps1` sobre `asvp_restore_check` | `postgres:18.7-trixie` + volumen temporal | Coincidencia de filas y SHA-256 del artefacto restaurado | `rows=2`, SHA-256 `c5cefa99...` idéntico | `0` | Verificación en DB/volumen temporal | `aprobada` |
| Ejecución remota GitHub Actions | Workflows en `.github/workflows/ci.yml` | Sin remotos ni primer push | Corrida verde en proveedor | No ejecutado por ausencia de remotos/push autorizados | N/A | Workflows listos y validados con `actionlint` | `no ejecutada` |

---

## 3. Cómo recuperar una evidencia por ID tras recrear contenedores

1. Detener y recrear los contenedores sin borrar los volúmenes nombrados (`-v` está prohibido en operación normal):
   ```powershell
   ./scripts/down.ps1
   ./scripts/up.ps1
   ```
2. Consultar y verificar la integridad byte-a-byte de la corrida por su UUID (sin reejecutar el job ni regenerar el archivo):
   ```powershell
   docker compose exec -T web php artisan asvp:smoke:verify 01a25e27-81e9-76a3-921f-4353d93a128c --expected-sha256=c5cefa994d270188e27af9c1e2a82dfee1af6db640aade744b7477370fcb04c7 --json
   ```
3. Abrir en el navegador `http://127.0.0.1:8888/smoke-runs/01a25e27-81e9-76a3-921f-4353d93a128c` para inspeccionar el estado técnico del job, el veredicto del criterio y el sello de **Integridad verificada**.

---

## 4. Excepción de seguridad registrada

- **`trivy image asvp-node:local`:** El único hallazgo con `FixedVersion` pertenecía a `tar@7.5.22` dentro del CLI global `npm` (`/usr/local/lib/node_modules/npm/node_modules/tar`, 22 CVEs `HIGH` `CVE-2026-140118`..`140252`, fix en `tar@8.0.0`/`8.0.2`), sin versión publicada de `npm` (`11.21.3` ni `12.2.3`) que lo corrija. Con autorización del responsable del 10/12/2026, se registró la excepción temporal acotada en [.trivyignore](../../.trivyignore) con vencimiento `2027-01-10`, aplicada únicamente a `asvp-node:local`.
