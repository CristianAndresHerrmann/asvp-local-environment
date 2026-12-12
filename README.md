# Autonomous Software Verification Platform (ASVP)

Plataforma web local de verificación de software adaptable al flujo de cada proyecto, implementada como monolito modular **Laravel + Inertia + React (TypeScript)** sobre **PostgreSQL 18** y **Docker Compose**, con costo monetario incremental cercano a cero y sin servicios de IA.

## Organización de repositorios

Siguiendo la instrucción del responsable posterior a la propuesta [D-03](docs/architecture/DECISIONS.md), el proyecto se organiza en tres repositorios Git locales independientes:

- **Raíz (`.`)**: infraestructura Docker Compose, scripts PowerShell, fixture técnico local, pruebas transversales E2E (Playwright), manifiesto de componentes (`manifest/components.json`), documentación y CI de integración. Ignora `/backend/` y `/frontend/` de forma anclada.
- **`backend/`**: monolito modular Laravel 13, migraciones, cola `database`, worker, jobs, pruebas Pest, Pint y PHPStan/Larastan.
- **`frontend/`**: páginas y componentes React 19 + TypeScript 6 + Inertia 3 + Vite 8 + Tailwind CSS 4, pruebas Vitest/RTL, ESLint y Prettier.

## Requisitos en host Windows

Solo se requieren **Git**, **Docker Desktop con plugin Docker Compose**, **PowerShell** y un navegador web. PHP, Composer, Node.js, npm, migraciones, linters, scanners y navegadores de prueba corren en contenedores.

## Arranque rápido (PowerShell)

```powershell
# 1. Bootstrap inicial desde checkout limpio
./scripts/bootstrap.ps1

# 2. Desarrollo con Vite HMR (http://127.0.0.1:8888 y Vite en :5173)
./scripts/up.ps1 -Dev

# 3. Modo compilado sin servidor Vite
./scripts/up.ps1

# 4. Ejecutar la misma batería de validación que CI
./scripts/validate-ci.ps1
```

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

## Asistentes de desarrollo

[Skills de ASVP](.agents/README.md) para refinar requerimientos, planificar, implementar, revisar y verificar aceptación desde la raíz del entorno.
