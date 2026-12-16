# Autonomous Software Verification Platform (ASVP)

Plataforma web local de verificación de software adaptable al flujo de cada proyecto, implementada como monolito modular **Laravel + Inertia + React (TypeScript)** sobre **PostgreSQL 18** y **Docker Compose**, con costo monetario incremental cercano a cero y sin servicios de IA.

## Organización de repositorios

Siguiendo la instrucción del responsable posterior a la propuesta [D-03](docs/architecture/DECISIONS.md), el proyecto se organiza en tres repositorios Git locales independientes:

- **Raíz (`.`)**: infraestructura Docker Compose, scripts PowerShell, fixture técnico local, pruebas transversales E2E (Playwright), manifiesto de componentes (`manifest/components.json`), documentación y CI de integración. Ignora `/backend/` y `/frontend/` de forma anclada.
- **`backend/`**: monolito modular Laravel 13, migraciones, cola `database`, worker, jobs, pruebas Pest, Pint y PHPStan/Larastan.
- **`frontend/`**: páginas y componentes React 19 + TypeScript 6 + Inertia 3 + Vite 8 + Tailwind CSS 4, pruebas Vitest/RTL, ESLint y Prettier.

## Requisitos en host Windows

Solo se requieren **Git**, **Docker Desktop con plugin Docker Compose**, **PowerShell** y un navegador web. PHP, Composer, Node.js, npm, migraciones, linters, scanners y navegadores de prueba corren en contenedores.

## Flujo de ramas

En los tres repos, creá las ramas de tarea desde `development` y abrí los PR con esa rama como base. `master` recibe las releases promocionadas desde `development`. Las pruebas previas combinan Docker Compose local y CI. El despliegue de la aplicación, cuando se configure, usará un único entorno desde `master`. [Flujo de ramas y releases](docs/architecture/CI_POLICY.md#flujo-de-ramas-y-releases)

## Arranque rápido (PowerShell)

```powershell
# 1. Bootstrap inicial desde checkout limpio
./scripts/bootstrap.ps1

# 2. Desarrollo con Vite HMR por defecto (https://asvp.local.com y Vite en :5173)
./scripts/up.ps1

# 3. Modo compilado sin servidor Vite
./scripts/up.ps1 -Compiled

# 4. Regenerar solo la documentación web local sin reiniciar servicios
./scripts/build-docs.ps1

# 5. Ejecutar la misma batería de validación que CI
./scripts/validate-ci.ps1
```

## HTTPS y Virtual Hosts locales (`*.local.com`)

El proxy inverso Nginx expone todos los servicios HTTP mediante HTTPS (`TLSv1.2`/`TLSv1.3`) con redirección automática desde HTTP (`80` → `443`):

- `https://asvp.local.com` → aplicación web principal (Laravel + Inertia + React)
- `https://vite.local.com` → servidor Vite HMR (`-Dev`)
- `https://fixture.local.com` → fixture técnico local
- `https://docs.asvp.local.com` → documentación web local generada automáticamente desde los Markdown vigentes del working tree ([guía de documentación y publicación](docs/operations/DOCUMENTACION_Y_PUBLICACION.md))

Para generar los certificados locales, instalar la CA raíz (`ASVP Local Development Root CA`) en el almacén de confianza de Windows y registrar los dominios en `hosts`, ejecutá en PowerShell como **Administrador**:

```powershell
./scripts/setup-tls.ps1
```

En entornos headless/CI (o sin elevación) podés generar solo los certificados con `./scripts/setup-tls.ps1 -NoHostInstall`.

> [!NOTE]
> En Windows, Hyper-V/WinNAT suele excluir el rango TCP `8080-8179`. Por defecto `.env.example` configura `APP_PORT=8888` en loopback (`http://127.0.0.1:8888`). Podés ajustarlo en `.env`.

## Documentación clave

- [Estado del proyecto](PROJECT_STATUS.md)
- [Decisiones arquitectónicas (D-05)](docs/architecture/DECISIONS.md)
- [Matriz de versiones y auditorías](docs/architecture/TECHNOLOGY_VERSIONS.md)
- [Política de CI y primer push](docs/architecture/CI_POLICY.md)
- [Guía de bootstrap en PowerShell](docs/operations/BOOTSTRAP_POWERSHELL.md)
- [Backup y restauración](docs/operations/BACKUP_RESTORE.md)
- [Informe de validación I1-03](docs/iterations/I1-03_INFORME.md)
- [Informe de validación I1-04](docs/iterations/I1-04_INFORME.md)
- [Informe de revisión y cierre I1-05](docs/iterations/I1-05_INFORME.md)

## Asistentes de desarrollo

[Skills de ASVP](.agents/README.md) para refinar requerimientos, planificar, implementar, revisar y verificar aceptación desde la raíz del entorno.
