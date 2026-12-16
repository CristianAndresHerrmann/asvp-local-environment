# Guía de Bootstrap en PowerShell (Windows)

Todo el ciclo de vida de ASVP se ejecuta en contenedores Docker. En el host Windows solo se necesitan **Git**, **Docker Desktop (con plugin `docker compose`)**, **PowerShell** y un navegador.

## 1. Bootstrap desde cero

```powershell
./scripts/bootstrap.ps1
```

Qué realiza el script:
1. Copia `.env.example` → `.env` y `backend/.env.example` → `backend/.env` si no existen.
2. Construye `asvp-php:local` (PHP 8.5.13 + Composer 2.11.4 + Xdebug 3.5.3), `asvp-node:local` (Node 24.24.0 + npm 11.21.3), `asvp-nginx:local` y `asvp-docs:local` (Python 3.13.18 + Pandoc 3.14).
3. Instala `vendor/` en el volumen Compose `asvp_backend_vendor` desde `composer.lock`, genera `APP_KEY`, e instala `node_modules` de `frontend/` y `tests/e2e/` en sus volúmenes Compose desde `package-lock.json` (evitando bloqueos de OneDrive).
4. Inicia `postgres` (creando `asvp_dev` y `asvp_test` con roles de mínimo privilegio) y `fixture`.
5. Ejecuta `php artisan migrate --force`, compila el frontend con `frontend-build`, genera los certificados TLS locales y compila la documentación web local en `asvp_docs_site` antes de levantar `web`, `worker` y `proxy`.

## 2. Operación diaria

- Levantar en modo desarrollo con Vite HMR (por defecto): `./scripts/up.ps1` (agregá `-SkipDocs` solo si necesitás omitir temporalmente la regeneración documental)
- Levantar en modo compilado (sin Vite): `./scripts/up.ps1 -Compiled`
- Regenerar solo la documentación web local sin reiniciar servicios: `./scripts/build-docs.ps1` (o `-Force` para ignorar la caché de fuentes)
- Validar documentación y virtual hosts HTTPS: `./scripts/verify-docs.ps1`
- Detener contenedores preservando volúmenes: `./scripts/down.ps1`
- Reconstruir imágenes y recrear servicios: `./scripts/rebuild.ps1` (o `-Dev`)
- Consultar logs: `./scripts/logs.ps1 -Service worker -Tail 100 -Follow`
- Ejecutar la suite completa local equivalente a CI: `./scripts/validate-ci.ps1`

## 3. Nota sobre puertos en Windows (Hyper-V / WinNAT)

Windows suele reservar rangos TCP dinámicos (por ejemplo `8080-8179`). Si al levantar `web` Docker devuelve `ports are not available: bind: An attempt was made to access a socket in a way forbidden by its access permissions`, verificá los rangos excluidos con:

```powershell
netsh interface ipv4 show excludedportrange protocol=tcp
```

El proyecto usa por defecto `APP_PORT=8888` en `.env.example` (`http://127.0.0.1:8888`) y `VITE_PORT=5173` (`http://127.0.0.1:5173`), ambos ligados exclusivamente a loopback `127.0.0.1`.

## 4. Certificados TLS y Virtual Hosts (`*.local.com`)

El servicio `proxy` (Nginx unprivileged) publica puertos `80` y `443` en `127.0.0.1` con redirección `301` de HTTP a HTTPS y certificados X.509 v3 locales emitidos por `ASVP Local Development Root CA`:

| Virtual Host | Servicio |
|---|---|
| `https://asvp.local.com` | Aplicación web Laravel + Inertia + React (`web:8080`) |
| `https://vite.local.com` | Servidor Vite HMR con WSS (`vite:5173`, perfil `dev`) |
| `https://fixture.local.com` | Fixture técnico local (`fixture:8090`) |
| `https://docs.asvp.local.com` | Documentación web local generada desde los Markdown vigentes (`asvp_docs_site`) |

Para generar o actualizar los certificados (incluyendo migraciones que agreguen nuevos subdominios), confiar en la CA raíz en Windows y actualizar el bloque gestionado del archivo `hosts`, ejecutá como **Administrador**:

```powershell
./scripts/setup-tls.ps1
```

Para generar únicamente los archivos de certificado (sin modificar `Cert:\LocalMachine\Root` ni `hosts`, útil en CI), usá:

```powershell
./scripts/setup-tls.ps1 -NoHostInstall
```
