# Actualizar y publicar la documentación

La versión vigente se mantiene en Markdown en `asvp-local-environment`. El Site privado se genera a partir de un commit integrado en `development` del repo raíz. El enlace «Fuente» en las páginas generadas identifica el commit publicado.

1. Desde el chat o el desarrollo local, consultar `PROJECT_STATUS.md` y los documentos afectados. Registrar decisiones acordadas, propuestas y resultados con su evidencia.
2. Abrir un PR a `development` en el repo raíz para actualizar los Markdown. Si el cambio nace en backend o frontend, enlazar el PR de implementación.
3. Integrar el PR después de validar el build documental. En Work, cargar el commit integrado, generar la carpeta del Site, actualizar el Site existente y verificar que el enlace «Fuente» coincida con el SHA de GitHub.
4. Para traer lo acordado desde Windows, ejecutar `git pull --ff-only` en `development` del repo raíz.

## Generar y verificar

El generador requiere Python 3.11 o superior y Pandoc 3.x. Desde la raíz del checkout, con el directorio de salida nuevo o vacío:

```powershell
$revisionDocs = git rev-parse HEAD
python scripts/build-docs.py --revision $revisionDocs --output docs-preview
```

Abrir `docs-preview/index.html` para revisar el resultado. Mantener la salida fuera de los commits del repo raíz. La CI comprueba que el contenido se genere y valida enlaces internos y anclas. Los enlaces externos se conservan y se revisan desde el navegador cuando el cambio los afecta.

Para publicar una página nueva, agregar su ruta a `docs/publishing/pages.json`. Mantener las rutas y anclas existentes al editar. El generador conserva los anexos y estilos de la copia histórica en `docs/reference/site/`. Los expedientes de Discovery originales siguen disponibles en ese archivo.

## Publicar desde Work

Pedir «Publicá la documentación de ASVP desde el último commit integrado en `development` del repo raíz». Work genera el sitio desde ese SHA y usa el flujo de publicación del Site existente, con su audiencia actual. Si se corrige un documento desde el chat, la edición se integra primero en GitHub. La publicación se completa cuando el Site muestra el SHA de origen en «Fuente».
