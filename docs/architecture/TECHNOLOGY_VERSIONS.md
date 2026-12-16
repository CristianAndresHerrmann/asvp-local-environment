# Matriz de Versiones, Digests y Auditorías · ASVP (I1-03)

**Fecha de verificación en fuentes oficiales y contenedores:** 10 de diciembre de 2026.

## 1. Imágenes base y herramientas en contenedores

| Componente | Previsto (I1-03) | Efectivo verificado | Origen oficial | Digest SHA-256 / Lock |
|---|---|---|---|---|
| PHP runtime base | PHP 8.5.13, Debian 13 Trixie | `php:8.5.13-cli-trixie` (`PHP 8.5.13`) | Docker Hub `library/php` | `sha256:e33c9c494e41d56e18c4e9609b98dbdeac68682916cd7d2917582492a6e15618` |
| Composer | `2.11.4` | `2.11.4` (2026-12-09) | `https://getcomposer.org/download/2.11.4/composer.phar` | SHA-256 `564e8ef1c09f08d3e3244b652e61379ee5153a8ea014debce0490ac9f81ec8de` |
| Xdebug | `3.x` compatible PHP 8.5 | `3.5.3` (PECL estable, `mode=off` por defecto) | `https://pecl.php.net/package/xdebug/3.5.3` | Instalado vía PECL en `docker/php/Dockerfile` |
| PostgreSQL | `18.7` | `postgres:18.7-trixie` (`PGDATA=/var/lib/postgresql/18/docker`, `VOLUME /var/lib/postgresql`) | Docker Hub `library/postgres` | `sha256:64c8b0d31e4ab6ea665e8426ea406a94bf52de3c05b3a4a8bf713704eefa9328` |
| Node.js LTS + npm | `24.24.0` + `11.21.3` | `node:24.24.0-trixie-slim` (`v24.24.0` + `npm 11.21.3`) | Docker Hub `library/node` | `sha256:dba4ec110a0d6a2f5c030319586a231e634325e344b80577e25f9cbf303aa6f7` |
| Playwright navegadores | `1.65.2` | `mcr.microsoft.com/playwright:v1.65.2-noble` | Microsoft Container Registry | `sha256:d25b33f3d4d72b7cdc149823ebe8ced8df5d9cd2ceb543cfc92e1bfac071d2e5` |
| Nginx proxy | `alpine-slim` | `nginxinc/nginx-unprivileged:alpine-slim` | Docker Hub `nginxinc/nginx-unprivileged` | `sha256:a8cb0f33d51fa107c96fd2bd3a71aaf564ec131e9d2bdf8700944f0ed8b170d7` |
| Python (docs-builder) | `3.13-alpine` | `python:3.13.18-alpine3.25` | Docker Hub `library/python` | `sha256:b47659d21a60135f52f162f9a9234784dcef99bdbaf6cd57c8486bfd0eddb29d` |
| Pandoc (docs-builder) | `3.x` | `pandoc/minimal:3.14` (`pandoc 3.14`) | Docker Hub `pandoc/minimal` | `sha256:652137d4297489195e767ab364849c905932de5e4e1a65442b94cede6bf7603e` |
| Gitleaks | Última estable | `zricethezav/gitleaks:v8.30.1` | Docker Hub / GitHub `gitleaks/gitleaks` | `sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f` |
| Trivy | Última estable | `aquasec/trivy:0.77.0` | Docker Hub / GitHub `aquasecurity/trivy` | `sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36` |
| actionlint | Última estable | `rhysd/actionlint:1.7.12` | Docker Hub / GitHub `rhysd/actionlint` | `sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667` |
| Docker Compose (host) | Ref. `5.8.1` | `v2.39.2-desktop.1` (`Docker 28.4.0`) | Plugin incluido en Docker Desktop Windows | N/A (herramienta del host) |

### Notas técnicas sobre imágenes y adaptación de Sail

1. **Adaptación del Dockerfile de Laravel Sail (`1.72.0`)**: El `Dockerfile` stock de Sail 8.5 parte de `ubuntu:24.04` e instala MySQL, MongoDB, Redis, Swoole, Memcached, Node, Bun, Yarn, Playwright y ffmpeg. En ASVP se conservó `laravel/sail:1.72.0` como dependencia dev en `backend/composer.json` y se adaptó el contenedor en [docker/php/Dockerfile](../../docker/php/Dockerfile) sobre `php:8.5.13-cli-trixie` (Debian 13 Trixie) con únicamente las extensiones necesarias (`pdo_pgsql`, `pgsql`, `zip`, `intl`, `bcmath`, `pcntl`), `xdebug 3.5.3`, `postgresql-client` y `apt-get upgrade -y` con usuario no-root `sail`.
2. **Composer `2.11.4` (PHAR vs imagen Docker)**: Al 10/12/2026 la imagen oficial `library/composer` en Docker Hub llega hasta `2.11.3`, mientras que Composer `2.11.4` (publicado el 09/12/2026) corrige 11 avisos de seguridad (incluido `GHSA-9hpw-685q-356f`). Por ello `docker/php/Dockerfile` descarga el PHAR oficial `2.11.4` verificando su SHA-256. Cuando `composer:2.11.4` se publique en Docker Hub, basta reemplazar ese `RUN` por `COPY --from=composer:2.11.4@sha256:<digest> /usr/bin/composer /usr/local/bin/composer`.

## 2. Paquetes Backend (`backend/composer.lock`)

| Paquete | Previsto | Efectivo (`composer.lock`) | Origen |
|---|---|---|---|
| `laravel/framework` | `13.46.0` | `v13.46.0` | `https://packagist.org/packages/laravel/framework` |
| `laravel/sail` | `1.72.0` | `v1.72.0` | `https://packagist.org/packages/laravel/sail` |
| `inertiajs/inertia-laravel` | `3.8.0` | `v3.8.0` | `https://packagist.org/packages/inertiajs/inertia-laravel` |
| `pestphp/pest` | `4.7.8` | `v4.7.8` | `https://packagist.org/packages/pestphp/pest` |
| `pestphp/pest-plugin-laravel` | `4.1.0` | `v4.1.0` | `https://packagist.org/packages/pestphp/pest-plugin-laravel` |
| `phpunit/phpunit` | `12.x` | `12.5.33` | `https://packagist.org/packages/phpunit/phpunit` |
| `laravel/pint` | `1.32.3` | `v1.32.3` | `https://packagist.org/packages/laravel/pint` |
| `phpstan/phpstan` | `2.4.0` | `2.4.0` | `https://packagist.org/packages/phpstan/phpstan` |
| `larastan/larastan` | `3.16.0` | `v3.16.0` | `https://packagist.org/packages/larastan/larastan` |

## 3. Paquetes Frontend (`frontend/package-lock.json`) y E2E (`tests/e2e/package-lock.json`)

| Paquete | Previsto | Efectivo (`package-lock.json`) | Origen |
|---|---|---|---|
| `react` / `react-dom` | `19.3.1` | `19.3.1` / `19.3.1` | `https://www.npmjs.com/package/react` |
| `@inertiajs/react` | `3.11.0` | `3.11.0` | `https://www.npmjs.com/package/@inertiajs/react` |
| `typescript` | `6.0.3` | `6.0.3` | `https://www.npmjs.com/package/typescript` |
| `vite` | `8.4.2` | `8.4.2` | `https://www.npmjs.com/package/vite` |
| `laravel-vite-plugin` | `3.2.1` | `3.2.1` | `https://www.npmjs.com/package/laravel-vite-plugin` |
| `@vitejs/plugin-react` | `6.3.1` | `6.3.1` | `https://www.npmjs.com/package/@vitejs/plugin-react` |
| `tailwindcss` / `@tailwindcss/vite` | `4.3.5` | `4.3.5` / `4.3.5` | `https://www.npmjs.com/package/tailwindcss` |
| `vitest` / `@vitest/coverage-v8` | Compatible Vite 8 | `5.1.2` / `5.1.2` | `https://www.npmjs.com/package/vitest` |
| `@testing-library/react` / `dom` / `jest-dom` / `user-event` | RTL + user-event | `16.3.3` / `10.4.2` / `8.0.0` / `14.6.14` | npm registry |
| `jsdom` | Compatible Vitest | `31.0.1` | `https://www.npmjs.com/package/jsdom` |
| `eslint` / `@eslint/js` / `typescript-eslint` / `eslint-plugin-react-hooks` / `eslint-config-prettier` | ESLint + TS + Hooks | `10.16.0` / `10.0.1` / `8.75.0` / `7.1.1` / `10.2.0` | npm registry |
| `prettier` | `3.x` | `3.10.2` | `https://www.npmjs.com/package/prettier` |
| `@playwright/test` (`tests/e2e`) | `1.65.2` | `1.65.2` | `https://www.npmjs.com/package/@playwright/test` |
| `shadcn/ui` | Solo componentes usados | No incorporado en I1-03 (adoptar bajo demanda en I1-04 con versión fijada) | N/A |

## 4. GitHub Actions (fijadas por SHA completo)

| Acción | Tag de referencia | SHA completo fijado |
|---|---|---|
| `actions/checkout` | `v7.0.1` | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| `actions/upload-artifact` | `v7.0.2` | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` |
| `actions/download-artifact` | `v8.0.2` | `9000827ccba6bdab643e8b6fd33ac0654aef8333` |
| `docker/setup-buildx-action` | `v4.4.1` | `f87e5991a6d7451dcb8d9637bfbc97413f497069` |

## 5. Auditorías y triage de vulnerabilidades (10/12/2026)

| Control | Resultado | Detalle y triage |
|---|---|---|
| `composer audit --locked` (con dev) | **0 advisories** | Packagist consultado el 10/12/2026. `laravel/framework 13.46.0` incluye el fix de `PKSA-7567-ypy7-f3yn` (`<13.44.1`, HIGH). |
| `npm audit` (`frontend/`) | **0 vulnerabilidades** | Sin hallazgos críticos, altos, medios ni bajos. |
| `npm audit` (`tests/e2e/`) | **0 vulnerabilidades** | Sin hallazgos críticos, altos, medios ni bajos. |
| `gitleaks` (raíz, `backend/`, `frontend/`) | **0 leaks** | Escaneo completo de los 3 repositorios sin secretos expuestos. |
| `trivy config` (`docker/`, `compose.yaml`) | **0 misconfigurations** | Tras agregar `USER sail` y `USER node` en los Dockerfiles (`DS-0002` resuelto). |
| `trivy image asvp-php:local` | **0 HIGH/CRITICAL con fix**; 110 HIGH + 2 CRITICAL *unfixed* en Debian 13.8; 446 MEDIUM + 326 LOW | Tras `apt-get upgrade -y` quedaron 0 vulnerabilidades corregibles de severidad HIGH/CRITICAL. Las 112 restantes (`linux-libc-dev`/paquetes base Debian) figuran sin versión corregida disponible en `trixie` al 10/12/2026. |
| `trivy image asvp-node:local` | **0 HIGH/CRITICAL con excepción autorizada** (`exit 0`); 46 HIGH *unfixed* en Debian; 60 MEDIUM + 66 LOW | Los 22 HIGH corresponden a `CVE-2026-140118`..`CVE-2026-140252` en `usr/local/lib/node_modules/npm/node_modules/tar@7.5.22` (fijados en `tar@8.0.0`/`8.0.2`). Ni `npm@11.21.3` ni `npm@12.2.3` publicaron todavía una versión con `tar@^8.0.2`. También figuran MEDIUM en `glob@13.0.6` (`CVE-2026-118773`, `CVE-2026-137196`, `CVE-2026-144291` dentro de `npm`, fix en `13.0.7`/`14.0.6`). **Excepción temporal autorizada el 10/12/2026** en [.trivyignore](../../.trivyignore) (`exp:2027-01-10`) exclusivamente para esos 22 CVEs de `tar@7.5.22` en `asvp-node:local`. |
| `trivy image asvp-nginx:local` | **0 HIGH/CRITICAL con fix** (`exit 0`) | Verificada el 16/12/2026 tras actualizar `docker/nginx/Dockerfile` (`apk upgrade --no-cache`). |
| `trivy image asvp-docs:local` | **0 vulnerabilidades** (`exit 0`) | Verificada el 16/12/2026 sobre `python:3.13.18-alpine3.25` (sin `pip`) + `pandoc/minimal:3.14`. |
