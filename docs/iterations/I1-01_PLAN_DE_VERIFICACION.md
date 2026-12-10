# I1-01 · Diseñar la primera verificación web

**Iteración 1 · Ficha de planificación · 8 de diciembre de 2026**

Como revisor, quiero verificar el mismo cambio a partir de un criterio cargado manualmente o tomado de un ticket o documento. Quiero poder comparar los resultados y rastrear cada expectativa, observación y veredicto hasta su fuente.

Esta tarea entrega el diseño del caso y el informe de referencia que guiarán la implementación. El escenario propuesto es un cupón de un solo uso en un comercio ficticio. Usa un dominio distinto de reservas y permite observar si repetir una operación produce un efecto adicional. [Roadmap de I1](https://asvp-cuaderno-discovery-7c21.cherrmann.chatgpt.site/roadmap.html)

## 1. Regla de negocio y precondiciones

**Criterio CUP-01, revisión 1.** En un pedido abierto y elegible de ARS 10.000, aplicar por primera vez el cupón válido de ARS 1.000 debe aceptarse y dejar el total en ARS 9.000. Un segundo intento de aplicar el mismo cupón al mismo pedido debe rechazarse y conservar ese total.

El fixture empieza con un pedido sin descuentos, un cupón válido asociado a ese escenario y un usuario de prueba con permiso para modificar el pedido. Cada caso comienza desde ese estado. Las operaciones son secuenciales. El fixture expone un resultado de negocio para cada solicitud y una lectura del total del pedido una vez completada la operación. La expectativa se fija antes de mirar la implementación. El diseño requiere observar aceptación o rechazo y el total, con libertad para decidir más adelante cómo representa esos resultados la API.

**Alcance de la regla.** Un uso por pedido, con descuento fijo y sin otros ajustes. La concurrencia, los vencimientos y la reutilización en otros pedidos se pueden evaluar con criterios propios si pasan a formar parte del caso.

## 2. Dos entradas para la misma verificación

| Campo | Entrada mediante ticket o documento | Entrada manual |
|---|---|---|
| Procedencia | Referencia al documento o ticket de ejemplo, revisión 1 y fragmento donde figura CUP-01. El usuario copia o selecciona el criterio y confirma las obligaciones. | Criterio escrito en la web y confirmado por el revisor. La plataforma conserva el texto, quién lo confirmó y la revisión asignada. |
| Expectativa | Primera aplicación aceptada con total de ARS 9.000. Segundo intento rechazado, conservando ARS 9.000. | Las mismas obligaciones, con los mismos datos y unidades. |
| Software y entorno | Commit exacto del fixture propio, versión de los datos de prueba y configuración local. | El mismo commit, los mismos datos y la misma configuración. |
| Resultado que se compara | Obligaciones, observaciones, veredictos y brechas de cobertura. | Debe coincidir en esos campos cuando las observaciones sean equivalentes. El identificador de corrida, los tiempos y la procedencia se conservan por corrida. |

El commit real se registrará al preparar el fixture. En esta ficha, «revisión de control» y «revisión con defecto» son referencias de diseño. Una PR puede ayudar a identificar el cambio cuando el equipo trabaja con PR. La evidencia de la ejecución queda asociada al commit que se probó.

## 3. Secuencia y matriz de escenarios

En cada corrida del caso principal, verificar las precondiciones, aplicar el cupón, observar el resultado y leer el total. Repetir la solicitud sobre el mismo pedido y volver a leer el total. Si la primera aplicación contradice el criterio, conservar el fallo y registrar que la segunda comprobación carece de la precondición prevista.

| Caso | Observación ilustrativa | Resultado esperado del verificador |
|---|---|---|
| Control correcto | Primera aplicación aceptada, total ARS 9.000. Segundo intento rechazado, total ARS 9.000. | Cuatro obligaciones aprobadas. |
| Rechazo con efecto indebido | Primera aplicación aceptada, total ARS 9.000. Segundo intento rechazado, total ARS 8.000. | El rechazo pasa. La conservación del total falla. |
| Falta el criterio autorizado | Hay una revisión identificada y falta acordar qué debe hacer un segundo intento. | Cumplimiento inconcluso para esa regla. Registrar la aclaración requerida. |
| Falta la lectura final | La segunda solicitud devuelve rechazo y el total final carece de una lectura concluyente. | Rechazo aprobado y conservación inconclusa. |
| Fixture indisponible | La preparación falla antes de enviar la primera solicitud. | Corrida bloqueada y causa identificada. |
| Evidencia de otro commit | Se aporta el resultado de una suite para una revisión distinta de la evaluada. | Identificar la discrepancia. La suite queda pendiente de evidencia válida para el commit actual. |
| Control de seguridad pendiente | El informe tiene registrado un control de autorización o dependencias que todavía carece de una prueba. | Cobertura pendiente para ese control. Los resultados funcionales conservan su propio veredicto. |

## 4. Informe de referencia

Ejemplo ilustrativo de la revisión con efecto indebido. Encabezado mínimo con proyecto, identificador de corrida, commit probado, fixture, criterio y procedencia. Cada fila enlaza la observación de esa corrida con la obligación correspondiente.

| Obligación | Esperado | Observación de ejemplo | Veredicto |
|---|---|---|---|
| CUP-01.1 · Primera aplicación | Aceptada | Aceptada | Aprobado |
| CUP-01.2 · Total inicial con descuento | ARS 9.000 | ARS 9.000 | Aprobado |
| CUP-01.3 · Segundo intento | Rechazado | Rechazado | Aprobado |
| CUP-01.4 · Total tras el segundo intento | ARS 9.000, igual al total previo | ARS 8.000 | Fallido |

El informe también debe mostrar el alcance técnico y de seguridad. Para este ejemplo, el control funcional incluye un escenario de robustez ante reintentos. La suite técnica independiente, el control de autorización y el análisis de dependencias figuran como pendientes cuando carecen de evidencia para esa revisión. El roadmap asigna su ejecución conjunta a I2.

Para repetir el escenario se necesita el commit, la versión del fixture, los datos iniciales, la secuencia de operaciones y la revisión del criterio. La evidencia mínima incluye resultados de ambas solicitudes y lecturas de total, asociados al mismo pedido y corrida.

## 5. Criterios de aceptación de la tarea de diseño

- La regla es verificable sin interpretación adicional sobre importe, elegibilidad, cantidad de usos o efecto del reintento.
- Las dos formas de entrada fijan las mismas obligaciones y permiten rastrear su procedencia. Se declara qué campos se comparan entre informes.
- La matriz incluye el control correcto, la contradicción observable, la ambigüedad, la falta de evidencia, el bloqueo y la discrepancia de revisión.
- El informe de referencia permite identificar cuál obligación falló y muestra las brechas de cobertura técnica y de seguridad.
- El diseño es viable con un fixture propio, datos ficticios y ejecución local sin servicios de pago ni IA. El stack, las pantallas y la integración automática con gestores se resuelven en tareas posteriores.

**Secuencia de trabajo.** Esta ficha es el insumo para diseñar el formulario de verificación y la pantalla de informe. Después se define cómo registrar y repetir la corrida. Las clasificaciones de esta ficha son resultados esperados. Las mediciones se registrarán al ejecutar el fixture.
