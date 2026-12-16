# Política de CI, Primer Push y Seguridad · ASVP

## 1. Organización de workflows (3 repositorios)

Siguiendo el diseño de I1-03, cada repositorio Git independiente posee su propio workflow de GitHub Actions y su propia configuración de Dependabot:

- **`backend/.github/workflows/ci.yml`** (`pull_request`; `push` en `development` y `master`): `actionlint`, `gitleaks`, build de imagen PHP 8.5.13 + Composer 2.11.4, `composer validate --strict`, `composer install`, `composer check-platform-reqs`, `composer audit --locked`, `pint --test`, `phpstan analyse`, `pest --coverage` contra PostgreSQL 18.7 (`asvp_test`), retención de `clover.xml` por 14 días.
- **`frontend/.github/workflows/ci.yml`** (`pull_request`; `push` en `development` y `master`): `actionlint`, `gitleaks`, `npm ci`, `tsc --noEmit`, `eslint`, `prettier --check`, `vitest run --coverage`, `npm run build` autónomo (sin Laravel), `npm audit --audit-level=high`, retención de cobertura y `manifest.json` por 14 días.
- **`.github/workflows/ci.yml`** (raíz, `pull_request`; `push` en `development` y `master`): `actionlint`, `gitleaks`, `validate-manifest.ps1 -Strict`, `docker compose config --quiet`, `trivy config`, ensamblado de revisiones exactas (`assemble-components.ps1`), `bootstrap.ps1`, `trivy image` sobre `asvp-php:local`, `asvp-node:local`, `asvp-nginx:local` y `asvp-docs:local`, `test-persistence.ps1` (smoke + persistencia tras recreación), `verify-docs.ps1 -ExpectClean` (Nginx, TLS, redirección HTTP→HTTPS y rutas documentales), `playwright` E2E sobre assets compilados, y limpieza `if: always()`.
- **`.github/workflows/docs.yml`** (raíz, `pull_request` y `push` en `development` y `master` filtrado por rutas documentales y de `docker/docs`, más `workflow_dispatch`): `trivy config` y `trivy image` sobre `asvp-docs:local`, compilación del sitio documental dentro de Docker (`build-docs.ps1 -Force`), validación de enlaces internos y compatibilidad directa con `scripts/build-docs.py`.

> [!IMPORTANT]
> Ningún workflow publica imágenes en registries ni realiza despliegues públicos. La entrega verificable de I1-03 son los artefactos de CI y los reportes locales.

## 2. Propiedad de imágenes y fijación de artefactos

- La raíz es dueña de `docker/php/Dockerfile` (`asvp-php:local`), `docker/node/Dockerfile` (`asvp-node:local`), `docker/nginx/Dockerfile` (`asvp-nginx:local`) y `docker/docs/Dockerfile` (`asvp-docs:local`), y aplica los controles de `trivy config` y `trivy image` en su CI.
- Todas las imágenes base y herramientas en contenedores se fijan por **tag concreto + digest SHA-256**.
- Todas las GitHub Actions se fijan por **SHA de commit completo de 40 caracteres**.
- El manifiesto `manifest/components.json` prohíbe ramas flotantes (`allow_floating_refs: false`). Para probar un cambio candidato de `backend` o `frontend`, se abre un PR a `development` en la raíz actualizando el SHA candidato en `manifest/components.json` junto al SHA fijado del otro componente.

## 3. Permiso mínimo para repositorios privados

- Cada workflow declara `permissions: { contents: read }`.
- Si `backend` o `frontend` son repositorios privados en GitHub, el workflow de integración de la raíz necesita leer ambos checkouts con un **Fine-grained Personal Access Token** (o GitHub App) con permiso mínimo **`Contents: Read-only`** sobre esos dos repositorios exclusivamente (sin permisos de escritura, administración ni paquetes), guardado como secreto de repositorio en la raíz.

## 4. Primer push y protecciones de rama en GitHub

1. Crear los 3 repositorios en GitHub (`asvp`, `asvp-backend`, `asvp-frontend`) sin inicializar README ni licencias en el proveedor.
2. En `backend/` y `frontend/`: crear primer commit local, agregar `origin` y hacer `git push -u origin main` (o `master`).
3. Anotar los SHAs de 40 caracteres reales y las URLs en `manifest/components.json` en la raíz.
4. En la raíz: verificar `./scripts/validate-manifest.ps1 -Strict`, crear primer commit y hacer `git push -u origin main`.
5. **Protecciones de rama disponibles:**
   - En repositorios **públicos** de plan gratuito GitHub Free: están disponibles *Require a pull request before merging*, *Require status checks to pass before merging* (con los checks de cada workflow) y *Do not allow bypassing* / Rulesets.
   - En repositorios **privados** en plan GitHub Free personal: las protecciones de rama clásicas y Rulesets con status checks requeridos tienen restricciones frente a GitHub Pro/Team (algunas reglas requieren repositorio público o plan pago). Mientras los repos sean privados en plan gratuito, ejecutar `./scripts/validate-ci.ps1` localmente antes de cada merge/push y revisar el estado de Actions tras el push.

### Flujo de ramas y releases

| Rama | Uso |
| --- | --- |
| `development` | Base de las ramas de tarea y destino de sus PR en raíz, backend y frontend. |
| `master` | Rama de releases. Recibe PR de promoción desde `development` cuando se decide publicar una versión. |

1. Desde la raíz, revisá el estado Git de cada repo afectado. Traé los cambios de `origin` y creá la rama de tarea desde `origin/development` sin tracking hacia `origin/development`: `git checkout --no-track -b iX-NN-<nombre-tarea> origin/development` (donde `X` es el incremento y `NN` el número de tarea). Si la tarea abarca varios repos, usá el mismo nombre de rama en cada uno. Se recomienda configurar globalmente `git config --global branch.autoSetupMerge simple` y `git config --global push.autoSetupRemote true` para que ningún `push` envíe commits directamente a `development` en lugar de publicar la rama del PR.
2. Abrí cada PR con base `development`. Validá el cambio en Docker Compose local y revisá la CI del repo. Cuando cambien componentes, la CI de integración del repo raíz valida su combinación mediante los SHAs candidatos en `manifest/components.json`.
3. Después de integrar los PR de componentes, verificá que el manifiesto del repo raíz apunte a las revisiones integradas. Si el merge cambió algún SHA, actualizalo en el PR de raíz y volvé a ejecutar la CI de integración antes de fusionarlo.
4. Para publicar una versión, promocioná los componentes que cambiaron y después el repo raíz. Verificá que el manifiesto identifique los commits revisados de la release. Cuando se implemente el deploy, el único entorno desplegado de la aplicación usará la revisión de release de `master` del repo raíz y los SHAs fijados en su manifiesto.

El entorno Docker local y GitHub Actions cubren la validación previa. Una rama o un entorno `staging` se podrá evaluar si surge una necesidad concreta de preproducción.

## 5. Cuotas y retención

- GitHub Free incluye **2.000 minutos/mes** en runners Linux estándar (`ubuntu-24.04`) para repos privados (ilimitados en repos públicos) y **500 MB** de almacenamiento de artefactos/paquetes.
- Para contener consumo y costos en cero:
  - `concurrency.cancel-in-progress: true` cancela ejecuciones obsoletas.
  - `timeout-minutes` acotados (10–25 min por job).
  - Retención de artefactos fijada en **14 días** (`retention-days: 14`).

## 6. Política de vulnerabilidades y actualizaciones

- **Bloqueantes (fallan CI):** secretos reales detectados por Gitleaks; vulnerabilidades **HIGH** o **CRITICAL** en `composer audit`, `npm audit` o `trivy`; fallos de tests, build, migraciones, tipos, formato o integridad de evidencia; fuente de advisories inaccesible.
- **Medias y bajas:** se registran con identificador (CVE/GHSA/PKSA), paquete/versión afectada, versión corregida y fecha en [TECHNOLOGY_VERSIONS.md](TECHNOLOGY_VERSIONS.md). Se corrigen dentro de la rama cuando hay parche compatible; cualquier excepción temporal requiere autorización explícita del responsable.
- **Actualizaciones:** Dependabot configurado semanalmente en los 3 repos (`composer`, `npm`, `docker`, `github-actions`) para revisión humana antes de actualizar locks/digests.
