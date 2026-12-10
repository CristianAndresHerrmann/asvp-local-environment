# A3 · Protocolo de evaluación del verificador

**Iteración 0 · Protocolo del piloto · 07/12/2026 · Para revisión**

## ¿Qué evidencia alcanza para un MVP?

Las cinco rondas de reservas ejercitaron diez pares criterio–variante de un solo dominio. Sirven para demostrar el mecanismo de verificación y reproducibilidad. Aún falta demostrar que una persona pueda usar la plataforma web con otra funcionalidad, vincularla a su proyecto y revisar evidencia de robustez y ciberseguridad.

### Evaluación mínima propuesta para el MVP web

| Dimensión | Caso candidato, con expectativas fijadas antes de la prueba | Evidencia exigida para aceptar el incremento |
|---|---|---|
| Transferencia y cumplimiento | Conservar reservas como regresión y reservar un segundo dominio, por ejemplo cupones de un uso. Incluir versión correcta, defecto conocido y criterio ambiguo. | Incorporar el nuevo criterio sin editar el clasificador central. Identificar el defecto, aprobar el control y señalar la ambigüedad. Mostrar todos los criterios acordados, incluidos los pendientes. |
| Código y robustez | Ejecutar o importar una suite de la revisión identificada. Repetir una operación que solo puede producir un efecto. | La suite y la prueba de reintento tienen resultados propios; un fallo deja el primer resultado y los valores antes/después disponibles para reproducción. |
| Seguridad funcional | En una app propia con datos ficticios, definir una acción permitida al supervisor y denegada al usuario ordinario. | Comprobar ambas expectativas, incluida la conservación del estado en el rechazo, y enlazarlas con el requisito de permisos y la versión probada. |
| Vulnerabilidades conocidas | Analizar un manifiesto o lockfile controlado con una dependencia que corresponda a un aviso público y un control con versión corregida. Fijar la versión del analizador y la fecha o revisión de su base. | El aviso esperado se identifica en la revisión afectada; el control corregido queda libre de ese aviso concreto. Registrar paquete, versión, fuente y aplicabilidad pendiente o revisada. Un escaneo bloqueado queda explícito. |
| Flujo web y atribución | Ingresar un cambio como ticket + revisión y otro como criterio manual + revisión. Incluir un reporte que corresponda a otro commit. | Llegar desde la pantalla del proyecto al informe y a su evidencia, repetir una corrida y detectar el reporte desalineado antes de adjudicarlo al cambio. Registrar duración, almacenamiento y gasto externo. |

**Regla de salida propuesta.** Antes de probar, congelar etiquetas y fijar por caso la señal observable. Publicar defectos detectados y omitidos, controles sanos señalados, abstenciones y cobertura por obligación con denominadores por dimensión. Para este conjunto pequeño se pide acertar los controles etiquetados, reproducir los fallos y completar el recorrido web sin servicios pagos. Una falla deja pendiente la dimensión afectada. Conservar el tiempo manual como comparador. El resultado respaldaría la utilidad de este MVP acotado; evaluar precisión general requiere una muestra más amplia e independiente.

**Estado.** El protocolo original que sigue conserva el diseño del piloto ejecutado. La evaluación ampliada y el ensayo E6 están pendientes. El alcance de seguridad propuesto para el MVP es autorización y dependencias conocidas. Los análisis de código o configuración pueden incorporarse después según el riesgo del proyecto. [Resultados observados](../discovery/EXPERIMENTS.md) · [MVP web](../product/MVP_DEFINITION.md)

## Pregunta y diseño previo a la ejecución

¿Un verificador determinístico, con expectativas escritas antes de ejecutar, distingue un defecto del límite inclusivo, un rechazo con efecto lateral y la imposibilidad de evaluar? La unidad es el par criterio–variante ejercitado por un escenario. El evaluador recibe un identificador de criterio y una interfaz HTTP de loopback. Las etiquetas de verdad y el selector de variante permanecen en el coordinador. El piloto evalúa ejecución y juicio sobre criterios ya estructurados. La interpretación de texto libre requiere un experimento distinto.

**Condiciones.** Diez plazas disponibles al inicio de cada caso, un solo escritor y operación sincrónica. La lectura HTTP del recurso es la observación aceptada. Respuesta de negocio explícita (aceptada/rechazada) y estado persistente durante la vida del fixture. Fixture nuevo por caso. El número HTTP exacto queda como evidencia contextual. El contrato experimental permite observar el resultado en el cuerpo de la respuesta.

| Caso | Variante y acción | Etiqueta esperada por criterio | Qué debe explicar |
|---|---|---|---|
| C01 | Control, pedir tres | aprobado | Límite inclusivo. |
| C02 | Control, pedir cuatro | aprobado | Rechazo y conservación. |
| C03 | Rechaza tres, pedir tres | fallido | Error de frontera. |
| C04 | Rechaza tres, pedir cuatro | aprobado | Este criterio sigue cumpliéndose en la variante defectuosa. |
| C05 | Descuenta al rechazar, pedir tres | aprobado | Separar detección por criterio y por variante. |
| C06 | Descuenta al rechazar, pedir cuatro | fallido | Rechazo correcto, disponibilidad 10 → 9. |
| C07 | Ticket ambiguo, sin umbral autorizado | inconcluso | Abstención por falta de oráculo. |
| C08 | Fixture no disponible antes de enviar | bloqueado | Fallo de preparación observado por el coordinador. |
| C09 | Rechazo observable, lectura final sin cantidad | inconcluso | Obligación de conservación indeterminada. |
| C10 | Criterio identificado, sin prueba diseñada | no cubierto | Hueco explícito en la matriz. |

## Repetición, métricas y criterio de salida

Ejecutar cinco rondas completas en procesos limpios de verificación, sin retries. Conservar por caso entrada, lecturas, respuesta, assertions, clasificación y motivo. Registrar runtime, plataforma, huellas SHA-256 de archivos, duración de ronda y tamaño de artefactos. La reproducción debe poder comparar la proyección semántica excluyendo puertos, identificadores de corrida y tiempos.

- TP y FN se cuentan sobre C03 y C06. TN y FP sobre C01, C02, C04 y C05. Un defecto sin señal de fallo cuenta como omisión para sensibilidad. Las abstenciones indebidas se informan además por separado, sin tratarlas como controles correctos.
- Sensibilidad = TP / 2 y tasa de falsos positivos = FP / 4 por ronda. Reportar aciertos de clasificación sobre los diez pares. La concordancia entre repeticiones se cuenta por pares con igual clasificación y assertions en las cinco rondas. Publicar conteos de bloqueados, inconclusos y no cubiertos.
- Cobertura de obligaciones para C02, C06 y C09: rechazo y conservación son dos checks distintos. Contar obligaciones con observación concluyente sobre obligaciones previstas. C07 y C10 no suman aprobaciones; C08 tampoco demuestra cobertura ejecutada.
- Éxito de E1: ambas variantes detectadas en el criterio afectado, controles con veredicto correcto y abstenciones justificadas. Éxito de E2: cinco rondas semánticamente concordantes, fixture indisponible identificado como bloqueado y reproducción posible desde el paquete. Un fallo de criterio abre revisión de observabilidad, oráculo o aislamiento de estado.
- Alcance estadístico: dos defectos diseñados a mano, un dominio, un autor de corpus y verificador. Cinco repeticiones del mismo par no equivalen a cinco casos independientes. Una futura evaluación ciega deberá reservar tickets y variantes congelados antes de modificar el evaluador.

Resultados y comandos en [Experimentos](../discovery/EXPERIMENTS.md). Los archivos ejecutables y las etiquetas están en [el directorio experimental](../../experiments/reservas/).
