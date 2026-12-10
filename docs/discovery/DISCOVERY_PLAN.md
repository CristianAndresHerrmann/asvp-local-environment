# Plan de descubrimiento de Autonomous Software Verification Platform

**Iteración 0 · Plan aprobado por el responsable del proyecto · 7 de diciembre de 2026**  
Seguimiento y punto de reanudación en [PROJECT_STATUS.md](../../PROJECT_STATUS.md).

## 1. Punto de partida y objetivo

El proyecto parte de una pregunta de ingeniería. Ante una implementación y un requisito escrito por separado, ¿podemos producir una prueba ejecutable que permita a otra persona revisar el veredicto y repetirlo? Un test que siempre pasa, una captura de la pantalla final y un agente que declara haber completado la tarea aportan información distinta. El discovery debe precisar cuándo esa información alcanza para sostener una conclusión sobre un criterio concreto.

El objetivo general es determinar si un desarrollador individual puede construir y validar autónomamente una primera capacidad de verificación independiente. Los insumos disponibles por diseño son requisitos controlados, aplicaciones propias o públicas, errores funcionales sembrados y datos ficticios. El aprendizaje y el costo de mantenimiento pesan en la elección. La disposición de terceros a pagar queda como hipótesis comercial.

**Objetivos específicos**

1. Delimitar qué afirmaciones de cumplimiento admiten un oráculo independiente y qué hacer con las ambiguas.
2. Identificar qué capacidades se pueden reutilizar y dónde una integración propia produciría valor verificable.
3. Determinar cómo probar al propio verificador y distinguir un defecto del producto de un error de la prueba.
4. Medir la viabilidad local y el aporte incremental de IA cuando haya una tarea que justifique su uso.
5. Dejar al menos una alternativa de MVP acotada con evidencia, costos, restricciones y una ruta de evolución.

La salida de esta fase es una recomendación fundamentada para análisis detallado. El stack, los límites de los repositorios, el uso de agentes y el alcance funcional permanecen abiertos.

## 2. Preguntas que guían la investigación

| ID | Pregunta | Cómo se resolvería |
|---|---|---|
| Q1 | ¿Qué necesita saber quien revisa un cambio, y qué parte puede expresarse como comportamiento observable? | Casos de uso y contraejemplos. Separar necesidad técnica documentada de hipótesis sobre usuarios. |
| Q2 | ¿Quién establece el resultado esperado? ¿Qué pasa si el ticket admite dos interpretaciones? | Derivar oráculos desde criterios independientes, documentar ambigüedades y ensayar abstención. |
| Q3 | ¿Qué ofrecen ya los runners, plataformas y agentes? ¿Qué evidencia entregan y se puede exportar? | Contrastar documentación, ejemplos reproducibles y condiciones de uso en una matriz común. |
| Q4 | ¿Cómo saber si el verificador detecta defectos reales y cuánto se equivoca? | Comparar su salida contra casos de referencia etiquetados antes de ejecutar y controles correctos. |
| Q5 | ¿Qué combinación de API, UI y asistencia de un modelo agrega información suficiente para justificar su costo? | Comparar alternativas sobre un mismo criterio y registrar qué puede observar cada una. |
| Q6 | ¿Qué entradas podrían tratarse localmente y bajo qué restricciones de confianza, recursos y acceso? | Separar control y ejecución, modelar amenazas y probar límites con cargas benignas. |
| Q7 | ¿Qué unidad puede desarrollar, versionar y mantener una sola persona? | Comparar complejidad operativa, sincronización entre repositorios, costo por corrida y capacidad de repetir el entorno. |

**Caso guía propuesto.** Una API ficticia de reservas acepta solicitudes de hasta tres plazas inclusive. Para una cuarta plaza debe rechazar la operación y conservar la disponibilidad. Este criterio permite distinguir dos observaciones independientes: la respuesta que recibe el usuario y el estado posterior. Una variante defectuosa puede responder con el rechazo esperado y aun así descontar una plaza. Un segundo ticket que diga únicamente «limitar las reservas grandes» permite comprobar si el verificador declara la ambigüedad. El caso es un instrumento de investigación reemplazable.

## 3. Secuencia de actividades

Esfuerzo relativo para una persona: **B** indica trabajo documental acotado, **M** requiere contraste de fuentes o un ensayo local y **A** requiere varias corridas o reconciliar evidencia de distintas actividades. **P0** identifica trabajo necesario para decidir viabilidad, **P1** profundiza una alternativa y **P2** puede diferirse si no influye en el MVP. No son duraciones ni compromisos de calendario. Las rutas de la tabla son destinos previstos, relativos a la raíz.

| Orden | Actividad y subactividades | Requiere | Prioridad / esfuerzo | Entregable y criterio de aceptación |
|---|---|---|---|---|
| A0 | Planificar el discovery. Fijar preguntas, dependencias, ensayos y condiciones de cierre. | Consigna de proyecto | P0 / B | Este plan y el estado inicial están disponibles para revisión. La ejecución comienza con aprobación explícita del plan. |
| A1 | Delimitar el problema. Describir quién verifica, qué recibe y qué decisión debe tomar. Trabajar un caso claro, uno ambiguo y un fallo de entorno. Definir requisito, criterio, oráculo, observación, evidencia y veredicto. | A0 aprobado | P0 / M | docs/discovery/PROBLEM_DEFINITION.md con glosario. Para cada caso se identifican expectativa, fuente, observación posible y límite de la conclusión. |
| A2 | Investigar antecedentes. Revisar literatura sobre oráculos, generación de pruebas, mutation testing y flakiness. Contrastar ejecutores, plataformas comerciales, agentes y análisis estático. | A1 para fijar criterios de comparación | P0 / M | docs/discovery/STATE_OF_THE_ART.md y COMPETITIVE_ANALYSIS.md. Una matriz distingue capacidad demostrada, afirmación del proveedor y dato desconocido. Cada alternativa relevante tiene fuente, fecha, alcance, integración, evidencia exportable, licencia o condiciones y costo conocido. |
| A3 | Diseñar cómo evaluar al verificador. Elaborar fixtures, etiquetar variantes, fijar checks esperados, condiciones de repetición y reglas de cómputo. Registrar hipótesis y criterios antes de correr. | A1 | P0 / M | docs/quality/BENCHMARKS.md y docs/discovery/EXPERIMENTS.md. Cada caso tiene un resultado esperado independiente. El protocolo indica cómo computar errores, abstenciones y cobertura y cómo repetir la corrida. |
| A4 | Explorar diseños. Comparar API-first, navegador y asistencia para interpretar criterios. Separar planificación, generación, ejecución y evaluación. Examinar persistencia, aislamiento, telemetría y organización Git. Identificar capacidades a aprender o reutilizar. | A1; incorporar resultados de A2 y protocolo de A3 al cerrar | P0 / M | docs/discovery/TECHNICAL_EXPLORATION.md y LEARNING_PATH.md. Al menos dos diseños se comparan por observabilidad, autonomía, costo y operación. Cada elección sensible queda vinculada a evidencia o a un ensayo pendiente. |
| A5 | Ejecutar los spikes indispensables sobre fixtures propios. Establecer línea base determinística, introducir fallos conocidos, repetir desde estado limpio y contrastar con etiquetas. Incorporar spikes opcionales según la alternativa. | A3; límites de ejecución definidos en A4 | P0 / A para la línea base; P1–P2 para extensiones | Actualizar EXPERIMENTS.md y BENCHMARKS.md. Conservar instrucciones, versiones, resultados brutos y limitaciones. Un experimento que refuta su hipótesis también se considera completado si otra persona puede reproducirlo. |
| A6 | Sintetizar viabilidad, producto y riesgos. Comparar un MVP de verificación de API con al menos otra alternativa. Derivar requerimientos preliminares y separar necesidades técnicas de demanda comercial. | A2, A4 y resultados críticos de A5 | P0 / M | docs/discovery/FEASIBILITY_AND_RISKS.md y docs/product/{PRODUCT_VISION,REQUIREMENTS,MVP_DEFINITION}.md. Cada MVP declara usuario, flujo completo mínimo, exclusiones, costo estimado, riesgo principal y cómo demostrar utilidad con recursos propios. |
| A7 | Consolidar la salida. Revisar contradicciones, elegir qué recomendar, definir primer incremento y dependencias posteriores. Someter las decisiones al responsable del proyecto. | A6 | P0 / B | docs/product/ROADMAP.md, docs/architecture/DECISIONS.md y PROJECT_STATUS.md. Cada decisión indica estado y fundamento. Los criterios de cierre se revisan uno por uno con evidencia o una brecha explícita. |

**Orden y trabajo en paralelo.** A1 va primero porque una comparación de herramientas carece de referencia hasta identificar qué decisión debe sostener una prueba. Después de A1, A2 y A3 son independientes: se puede investigar el mercado mientras se prepara el benchmark sin adoptar la semántica de una herramienta. A4 puede empezar en ese mismo tramo con un boceto de límites de confianza. Se completa al contrastarlo con A2 y A3. A5 espera el protocolo para evitar ajustar las expectativas al resultado observado. En un proyecto individual, estas dependencias habilitan alternar trabajo; no requieren varios equipos. El producto y el roadmap se consolidan tras conocer los resultados críticos.

## 4. Incertidumbres y experimentos candidatos

Todos los experimentos están **propuestos, sin ejecutar**. Los tamaños y umbrales siguientes son criterios sugeridos para un piloto y requieren revisión antes de medir. Un corpus pequeño sirve para refutar una alternativa o habilitar el incremento siguiente. La precisión en otros sistemas requerirá una evaluación posterior.

| Ensayo | Incertidumbre e hipótesis | Protocolo mínimo | Señal de decisión | Prioridad / esfuerzo |
|---|---|---|---|---|
| E1 · Oráculo y defectos funcionales | ¿El criterio basta para distinguir cumplimiento, defecto y ambigüedad? Un oráculo escrito antes de mirar las variantes podría hacerlo. | Usar fixture local y cliente HTTP. Ejecutar el caso guía contra control correcto y dos variantes, una con error en el límite y otra con efecto lateral indebido. Agregar ticket ambiguo. Conservar solicitud, respuesta saneada, estado antes/después y assertion. | Se espera que pase el control, se detecten ambos defectos y se declare inconcluso el ticket ambiguo si no hay otra fuente autorizada. Si falla una condición, identificar si el problema está en el criterio, la observación o el evaluador. | P0 / M |
| E2 · Reproducción y diagnóstico | ¿El mismo caso produce el mismo veredicto desde cero? ¿El sistema diferencia una falla del entorno? | Repetir E1 en cinco procesos limpios con fixture reinicializado, mismo artefacto y semilla. En otra corrida dejar indisponible el fixture. Reproducir desde el manifiesto local. | Se espera concordancia en las cinco repeticiones y estado bloqueado al perder el fixture. Una discrepancia obliga a revisar aislamiento de estado o clasificación. Cinco corridas estables son evidencia limitada. | P0 / M |
| E3 · Aislamiento mínimo | ¿Se pueden imponer desde afuera límites locales para el tipo de carga admitida? | Ejecutar una carga benigna que intente leer un archivo centinela ficticio fuera de su directorio permitido y otra que exceda el tiempo asignado. Observar permisos, terminación, residuos y limpieza. | Acceso al centinela denegado, timeout aplicado por el supervisor y directorio efímero retirado. Si falla, restringir el tipo de carga y revisar el diseño. Estos controles puntuales tienen alcance limitado. | P0 si se admite código ajeno o generado; M |
| E4 · Interpretación asistida | ¿Un modelo recupera checks esperados que una plantilla omite, con un costo tolerable? | Comparar plantilla y un modelo sobre los mismos tickets reservados, incluyendo uno ambiguo. Fijar rúbrica, prompts, límite de gasto y criterios antes de la corrida. Usar el evaluador determinístico de A3. | Medir checks correctos adicionales, expectativas inventadas, abstenciones, tokens, latencia y costo por ticket. Conservar asistencia solo si aporta cobertura correcta bajo el límite acordado y evita inventar expectativas críticas. | P1 si se considera IA / M |
| E5 · Valor adicional de UI | ¿Qué defecto visible al usuario escaparía a validar la API? | Comparar cliente HTTP y un runner de navegador con una UI mínima que muestre una confirmación incorrecta ante una respuesta de rechazo. Repetir con la UI correcta. | El E2E distingue las dos UI y puede repetirse. Registrar tiempo de ejecución y mantenimiento agregado para decidir si conviene incluirlo en el MVP. | P2, o P0 si se recomienda UI como núcleo / M |

**Cómo leer las métricas.** La unidad de análisis propuesta es el par criterio–variante. Registrar por separado los defectos detectados y omitidos, los controles correctos señalados como defectuosos, y los pares bloqueados, inconclusos o no cubiertos. Publicar conteos y denominadores junto con cualquier tasa. Un *retry* conserva el primer resultado. Los veredictos propuestos significan: *aprobado* cuando las observaciones exigidas satisfacen el oráculo, *fallido* ante una contradicción observada, *bloqueado* si un prerrequisito impide ejecutar, *inconcluso* cuando falta base para decidir y *no cubierto* cuando todavía no existe una prueba para ese criterio.

**Trazabilidad a comprobar.** Para el efecto lateral del caso guía, el recorrido sería Q2 → criterio «el rechazo conserva disponibilidad» → comparación del estado antes/después → E1 → evidencia de esa corrida → decisión sobre el alcance API. Si la API solo expone el código de respuesta y no permite observar la disponibilidad por un medio aceptado, ese aspecto del criterio queda inconcluso. Guardar el identificador y versión del criterio, prueba, fixture, implementación y corrida permitirá inspeccionar el vínculo.

## 5. Investigación y decisiones abiertas

- **Antecedentes.** Examinar Playwright y sus Test Agents, Selenium y Cypress como candidatos de automatización; TestSprite, QA.tech, Momentic, QA Wolf, mabl y Meticulous como alternativas a caracterizar; Sonar como referencia de análisis estático. Comprobar para cada uno qué problema cubre, quién define el oráculo, qué se ejecuta, qué se exporta y qué se paga. Verificar nombre, disponibilidad y condiciones al realizar A2. Indicar «sin evidencia pública suficiente» cuando corresponda.
- **Puntos de partida consultados el 07/12/2026.** Para A1, la revisión de Barr et al. introduce el problema de distinguir comportamiento correcto e incorrecto. Para A2 y A5, la documentación de Playwright permite investigar qué contiene una traza y qué se necesita además para emitir un veredicto. [The Oracle Problem in Software Testing: A Survey](https://doi.org/10.1109/TSE.2014.2372785) · [Playwright Trace Viewer](https://playwright.dev/docs/trace-viewer).
- **Organización Git.** A4 comparará raíz de coordinación con clones independientes, monorepo y submodules. Para la primera opción se evaluarán exclusiones explícitas de carpetas de componentes, manifiesto de URL y revisión, bootstrap repetible y CI de integración contra revisiones fijadas. La prueba de suficiencia será explicar cómo un checkout limpio reproduce una combinación conocida y cómo se integra un cambio transversal. Crear un componente separado requerirá justificar su ciclo de vida.
- **Aprendizaje.** Partir de experiencia previa en APIs, desarrollo full-stack y CI. En A1–A3 priorizar oráculos, diseño de casos y medición del verificador. En A4–A5 incorporar aislamiento y reproducibilidad mediante ensayos. Reservar agentes múltiples, análisis de impacto o microVMs para una restricción observada que motive estudiarlos.
- **Riesgos iniciales.** Prioridad alta para oráculos derivados del mismo código evaluado (Q2/E1), fallos de entorno confundidos con defectos (Q4/E2) y ejecución con permisos excesivos (Q6/E3). Prioridad media para sobreajuste al corpus propio (A3, separar desarrollo y evaluación), crecimiento del alcance (A6, comparar exclusiones) y costo variable de inferencia (Q5/E4). Son apreciaciones preliminares. A6 registrará causa, probabilidad, impacto, mitigación, estado y evidencia.
- **Economía y autonomía.** En A5 se distinguirán gastos monetarios, consumo local y tiempo del desarrollador. Registrar hardware, duración, almacenamiento por corrida y, si aplica, tarifa fechada y uso de tokens. En A6 estimar costo por validación con supuestos explícitos. Una demo reproducible con datos propios puede validar factibilidad técnica; la demanda comercial queda pendiente de evidencia independiente.

## 6. Cierre y revisión

El discovery podrá cerrarse cuando se pueda responder afirmativamente y con referencia documental a cada condición aplicable.

- ¿El dominio tiene límites, actores y al menos un caso cuya expectativa, observación y evidencia pueden explicarse de punta a punta?
- ¿Se compararon antecedentes técnicos y comerciales, al menos dos enfoques/MVP y sus límites, con fuentes fechadas?
- ¿Se ejecutaron E1 y E2, y los ensayos que sean críticos para el MVP recomendado? ¿Se conocen sus resultados, fallas y condiciones de reproducción?
- ¿La evidencia permite sostener que una persona puede validar al menos un MVP con datos y herramientas accesibles, dentro de un costo explicado?
- ¿Hay una visión, requerimientos preliminares con origen, estrategia de repositorios, learning path y primer incremento verificable?
- ¿Las incertidumbres residuales tienen consecuencia, ensayo o criterio para diferirlas? ¿Riesgos, decisiones y estado del proyecto son coherentes?

Si una condición crítica falla, registrar qué alternativa queda descartada o qué experimento adicional permitiría revisar el resultado. La aprobación del plan autoriza iniciar A1. Las decisiones posteriores de producto y arquitectura se presentan por separado para aprobación.

**Mantenimiento.** Al terminar una actividad, actualizar el documento de su fila y el estado del proyecto con evidencia obtenida, preguntas pendientes y siguiente dependencia habilitada. Consolidar en el repositorio raíz cuando exista. Los documentos previstos en este plan se crean al producir contenido para ellos.
