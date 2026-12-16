# Documentación local y publicación · ASVP

Los archivos Markdown versionados en el repositorio raíz (`asvp-local-environment`) constituyen la fuente de verdad de la documentación. El entorno local y el Site privado en ChatGPT Sites reutilizan el mismo generador ([`scripts/build-docs.py`](../../scripts/build-docs.py)) y el mismo índice de páginas ([`docs/publishing/pages.json`](../publishing/pages.json)).

## 1. Arquitectura local (`https://docs.asvp.local.com`)

```text
  Markdown vigentes + docs/reference/site/ (ro)
                     │
                     ▼
     [docs-builder] asvp-docs:local (Python 3.13 + Pandoc 3.14)
       └─ build-docs.py -> staging -> validación de enlaces/anclas -> swap atómico
                     │
                     ▼
          Volumen Docker: asvp_docs_site (/output/current)
                     │ (montaje :ro)
                     ▼
       [proxy] Nginx unprivileged (https://docs.asvp.local.com)
```

- **Aislamiento y reproducibilidad**: `docs-builder` (`profiles: ["tools"]` en `compose.yaml`) corre con usuario no-root (`1001:1001`), sistema de archivos raíz de solo lectura, `network_mode: none`, sin acceso a `.env` ni al socket de Docker, y monta únicamente las fuentes documentales en modo `:ro`. No requiere Python ni Pandoc en el host Windows.
- **Publicación atómica**: cada generación se construye primero en un directorio temporal dentro del volumen `asvp_docs_site`. Solo cuando `build-docs.py` finaliza sin errores, se reemplaza atómicamente el enlace simbólico `current`. Si ocurre un error (por ejemplo, un enlace interno roto o un fallo de Pandoc), Nginx conserva intacta la última versión válida publicada y el comando devuelve un código de salida distinto de cero.
- **Archivo histórico preservado**: `docs/reference/site/` se mantiene intacto como recurso histórico y fuente de estilos/anexos; nunca se sobrescribe.

## 2. Generación automática y regeneración manual

- **Automática**: `./scripts/bootstrap.ps1`, `./scripts/up.ps1` y `./scripts/up.ps1 -Compiled` regeneran la documentación automáticamente antes de levantar `proxy`. Si una falla documental bloquea el arranque de `up.ps1` mientras editás un borrador incompleto, podés usar `./scripts/up.ps1 -SkipDocs`.
- **Manual sin reiniciar servicios**: tras editar cualquier Markdown, ejecutá:

```powershell
./scripts/build-docs.ps1
```

Luego recargá el navegador en `https://docs.asvp.local.com`. No reinicia `web`, `worker`, `postgres`, `fixture` ni `proxy`.

- **Caché por huella SHA-256**: si las fuentes, la revisión Git y el estado del working tree no cambiaron respecto de la última publicación válida, `build-docs.ps1` omite la reconstrucción. Usá `./scripts/build-docs.ps1 -Force` para forzar una reconstrucción completa.

## 3. Cambios locales sin confirmar vs. versión integrada

| Entorno | Fuente | Etiqueta en encabezado/pie | Publicación automática |
|---|---|---|---|
| **Local (`https://docs.asvp.local.com`)** | Working tree actual (incluye cambios sin commit) | Si hay cambios locales: `Vista local (sin confirmar)` y `Versión local modificada · base <sha> (cambios sin confirmar)` | No publica en ChatGPT Sites |
| **GitHub / CI** | Commit integrado en `development` o `master` | `Acceso privado` y `Fuente <sha>` | Valida build, enlaces, Nginx y seguridad |
| **ChatGPT Sites (Work)** | Commit integrado en `development` del repo raíz | `Acceso privado` y `Fuente <sha>` | Manual desde Work |

## 4. Agregar páginas nuevas

1. Creá o editá el documento Markdown con un encabezado de nivel 1 (`# Título`).
2. Registrá la ruta HTML y el archivo fuente en [`docs/publishing/pages.json`](../publishing/pages.json).
3. Ejecutá `./scripts/build-docs.ps1` para verificar enlaces internos, anclas y navegación tanto en la vista local como en futuras publicaciones del Site.

## 5. Migración desde `docs.local.com` y resolución de problemas

Si ya tenías ASVP instalado con el dominio anterior (`https://docs.local.com`):

1. Actualizá tu copia del repositorio raíz (`git pull --ff-only` en `development`) y ejecutá una vez en PowerShell **como Administrador**:

```powershell
./scripts/setup-tls.ps1
```

El script detecta que al certificado servidor existente le falta el SAN `docs.asvp.local.com` (el wildcard `*.local.com` no cubre subdominios de segundo nivel), **reutiliza la CA raíz local existente** (ya confiada por Windows), regenera únicamente `local.com.crt`/`local.com.key` y actualiza el bloque `# BEGIN ASVP LOCAL DOMAINS` del archivo `hosts` preservando tus demás entradas.

2. Ejecutá `./scripts/up.ps1` (o `./scripts/up.ps1 -Compiled`). Si el certificado se actualizó mientras `proxy` estaba corriendo, `up.ps1` recarga Nginx automáticamente.
3. Si el navegador sigue mostrando error de dominio o certificado:
   - Verificá que `C:\Windows\System32\drivers\etc\hosts` contenga `127.0.0.1 docs.asvp.local.com` y ejecutá `ipconfig /flushdns`.
   - Verificá los SAN del certificado con `openssl x509 -in docker/nginx/certs/local.com.crt -noout -ext subjectAltName`.
   - Ejecutá `./scripts/verify-docs.ps1` para validar Nginx, TLS, redirección `301` HTTP→HTTPS y rutas principales de forma determinística.

## 6. Publicación en ChatGPT Sites (Work)

1. Abrí un PR a `development` en el repo raíz para integrar los Markdown actualizados y verificá que pasen los workflows de CI.
2. Desde Work, pedí: «Publicá la documentación de ASVP desde el último commit integrado en `development` del repo raíz».
3. El flujo de publicación ejecuta `python scripts/build-docs.py --revision <sha> --output <dir>` (sin `--dirty`) y conserva el enlace «Fuente» apuntando exactamente al SHA de GitHub.
