# A6 · Visión preliminar de producto

**Propósito del proyecto · Actualizado el 08/12/2026.** Ayudar a quien revisa una entrega de software a decidir, con evidencia independiente, si implementa todo lo acordado, si el código y sus integraciones se comportan de manera robusta y qué riesgos de ciberseguridad o de calidad quedan abiertos. La plataforma debe poder reunir distintas pruebas sobre la misma versión del sistema y explicar el alcance de cada conclusión.

## Qué significa verificar una entrega completa

| Pregunta del revisor | Qué contrastaría la plataforma | Evidencia para decidir |
|---|---|---|
| ¿Se construyó todo lo pedido? | Requerimientos, reglas de negocio, actores, permisos y criterios de aceptación contra el comportamiento observable. | Matriz que incluye todos los criterios acordados, también los omitidos, ambiguos o sin prueba. Para cada obligación: expectativa, observación y veredicto. |
| ¿El software es robusto? | Código, componentes e integraciones frente al uso normal, límites, errores, reintentos y recuperación. Según el cambio, usar pruebas unitarias, de integración, API, E2E, regresión y análisis estático. | Resultado de cada suite, versión del código, escenarios y efectos observados. Por ejemplo, comprobar si un reintento duplica una operación. |
| ¿Qué riesgos de seguridad se identificaron? | Controles exigidos a la aplicación, como autorización por rol, y señales defensivas en código, dependencias o configuración de la versión revisada. | Evidencia de controles probados y registro de hallazgos con regla o aviso, ubicación o componente, versión, severidad informada, aplicabilidad y estado de revisión. |
| ¿Tiene las demás cualidades necesarias para su uso? | Elegir atributos según usuarios, riesgos y contexto: rendimiento, confiabilidad, integridad de datos, mantenibilidad, accesibilidad, usabilidad o compatibilidad. Acordar criterio y método para cada atributo relevante. | Por ejemplo, latencia p95 bajo una carga definida o finalización de un flujo con teclado. Cuando se necesita juicio humano, conservar la rúbrica y quién lo evaluó. |

**Qué le queda al revisor.** Un informe por versión que muestra alcance acordado, cobertura real, contradicciones, hallazgos pendientes y evidencia faltante. “Completo” se evalúa respecto de una base de requerimientos identificada. Cuando falta una expectativa o un umbral, la plataforma debe señalar qué habría que precisar. Un resultado favorable de las pruebas funcionales puede coexistir con una vulnerabilidad pendiente de revisión.

**Ejemplo ilustrativo.** Si el ticket exige que solo un supervisor cancele una reserva y que las plazas se restituyan una sola vez, el control funcional observa la cancelación y el saldo. La prueba de robustez repite la operación y mide el saldo final. El control de seguridad compara los roles autorizados y verifica que el rechazo conserve el estado. Un aviso sobre una dependencia de esa versión se registra aparte, con su propia evidencia. Este ejemplo amplía la visión del producto y queda pendiente de ensayo.

| Usuario potencial | Situación | Salida que usaría |
|---|---|---|
| Desarrollador individual | Revisa un cambio propio o generado por un agente. | Informe por criterio con pasos de reproducción, expectativa original y lecturas. |
| Revisor de PR / SDET | Necesita distinguir una regresión funcional de una prueba bloqueada o incompleta. | Comparación entre versiones e intentos, obligaciones observadas y pendientes. |
| Responsable del requisito | Un ticket permite interpretaciones incompatibles. | Pregunta concreta junto con el fragmento ambiguo y sus consecuencias para el veredicto. |

**Flujo principal.** Seleccionar versión del criterio y fixture, ejecutar un escenario, inspeccionar el primer resultado y repetir desde limpio. Flujos secundarios: registrar ambigüedad, ver una obligación pendiente de observación y comparar un intento posterior sin alterar el historial.

**Objetivos.** Reducir el costo de revisar efectos funcionales, conservar el vínculo entre requisito y evidencia y permitir que la prueba pueda salir de la plataforma. En el próximo incremento interesa medir tiempo de incorporación de un segundo criterio, reproducibilidad del defecto y número de expectativas corregidas por una persona. Los objetivos de ahorro no cuentan aún con una línea base humana.

**Posicionamiento a contrastar.** Plataforma web local o self-hosted para revisar funcionalidades con los requisitos, repositorios y PR que ya usa cada proyecto. Un runner o CLI puede alimentar el informe web. La integración de servicios de IA queda fuera de la versión actual. Publicar corpus, formato y ejemplos como OSS podría facilitar replicación y aprendizaje. Un servicio posterior podría cobrar por historial compartido y ejecución gestionada si hay demanda y si el aislamiento es suficiente. No hay usuarios entrevistados ni ingresos atribuidos al producto. [Alternativas](MVP_DEFINITION.md) · [Antecedentes](../discovery/COMPETITIVE_ANALYSIS.md)
