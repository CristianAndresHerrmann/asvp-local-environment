# Evidencia de aceptación

## Registro reproducible

| Campo | Qué conservar |
| --- | --- |
| Identidad | Proyecto, ID de corrida, repositorio y SHA del sistema evaluado. SHAs de raíz y componentes cuando la corrida usa ASVP ensamblado. Marcá cambios locales si existen. |
| Oráculo | Fuente autorizada, revisión, ID de obligación y valor esperado. |
| Entradas | Perfil, comandos, versión del fixture y datos con su estado inicial. Usá referencias recuperables y datos ficticios. |
| Observación | Valor observado y su procedencia. En cambios de estado, verificá que las lecturas correspondan a la misma entidad. |
| Artefactos | Ruta o ID recuperable, hash cuando se use el contrato de importación, salida relevante y motivo del veredicto. Redactá credenciales y datos sensibles antes de compartir. |
| Reintentos | ID original, causa del reintento, cambios de entradas y resultado de cada intento. |

## Ejemplo de I1-04

La regla ilustrativa del cupón deriva de [I1-01](../../../../docs/iterations/I1-01_PLAN_DE_VERIFICACION.md). Los valores observados de esta tabla son un ejemplo de diseño.

| Obligación | Esperado | Observado ilustrativo | Veredicto ilustrativo | Evidencia esperada |
| --- | --- | --- | --- | --- |
| CUP-01.3 | El segundo uso del mismo cupón se rechaza. | Rechazado. | Aprobado. | Respuesta de la segunda solicitud. |
| CUP-01.4 | El mismo pedido conserva ARS 9.000 después del rechazo. | ARS 8.000. | Fallido. | Lectura del pedido antes y después del segundo uso. |

Una lectura final ausente deja CUP-01.4 inconclusa si el control se ejecutó. Un fixture inaccesible durante la preparación bloquea el control. Una suite verde puede coexistir con el fallo de CUP-01.4.
