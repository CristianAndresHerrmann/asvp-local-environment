<a id="a7--roadmap-de-la-plataforma-web"></a>

# A7 · Roadmap de la plataforma web

**Conforme como base revisable · 08/12/2026.** La secuencia depende de la dirección web de A4. El objetivo operativo es ejecución local con gasto externo incremental cercano a cero.

<div class="table-wrap" tabindex="0">

| Incremento                   | Resultado que puede revisar el usuario                                                                                                                   | Evidencia de salida                                                                                                                                              |
|------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| I1 · Flujo web mínimo        | Crear proyecto, cargar criterio desde ticket/documento o manualmente, fijar revisión, lanzar una verificación sobre fixture propio y navegar al informe. | Un mismo flujo admite dos formas de entrada. La evidencia identifica versión y fuente. Una regla nueva de otro dominio se incorpora sin alterar el clasificador. |
| [I2 · MVP candidato](../iterations/I2_PLAN_DEL_INCREMENTO.md)           | Añadir robustez, resultados de suite, control de permisos y hallazgos de dependencias en la misma revisión.                                              | Ejecutar la evaluación ampliada de A3, comparar con el trabajo manual y reproducir desde limpio. Informar resultados, omisiones y costos.                        |
| I3 · Integraciones según uso | Automatizar la fuente que más trabajo manual demande, por ejemplo importar PR y ticket vinculados o recibir reportes de CI.                              | El informe conserva procedencia, revisión y primer intento. Un reporte de una revisión distinta se detecta antes de combinar evidencia.                          |
| Extensiones                  | Cobertura E2E de la aplicación evaluada, otros atributos de calidad y análisis defensivo de código/configuración.                                        | Elegir cada extensión por riesgo o brecha de observación demostrada. Antes de aceptar ejecución de código ajeno, evaluar el aislamiento en E3.                   |

</div>

La interfaz web forma parte de I1. Automatizar el navegador para probar una aplicación es otra capacidad, que depende del caso. Los servicios de IA quedan fuera de los incrementos actuales. Un eventual uso auxiliar requeriría facilidad demostrada y costo incremental cero. Las expectativas y veredictos se mantienen independientes del modelo. [Condiciones de evaluación](../quality/BENCHMARKS.md) · [Decisiones](../architecture/DECISIONS.md)

<a id="iteración-1--primera-verificación-web-reproducible"></a>

## Iteración 1 · Primera verificación web reproducible

**Demostración de salida.** Un desarrollador abre la web local, crea un proyecto propio y evalúa un cambio identificado por su commit. Hace dos corridas equivalentes: en una toma los criterios de un ticket o documento y en la otra los ingresa manualmente. Ambas conservan su origen y muestran el mismo juicio para las mismas expectativas y observaciones. Se puede abrir la evidencia y repetir el caso sin cuenta externa ni gasto de inferencia.

<div class="table-wrap" tabindex="0">

| Orden | Trabajo                                                                                                                                            | Condición de terminado                                                                                                                                                                                                               |
|-------|----------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1     | [I1-01 · Plan de verificación del cupón](../iterations/I1-01_PLAN_DE_VERIFICACION.md) · Validado en diseño.                                        | Definir usuario, precondiciones, versión, acción, efecto observable y expectativa. Incluir control correcto, segundo intento sin descuento adicional y resultados esperados si faltan criterios o evidencia.                         |
| 2     | [Diseñar la entrada común y el recorrido de pantallas](../iterations/I1-02_FLUJO_DE_VERIFICACION.md) · Validado en diseño.                         | Documentar proyecto, fuente/versionado del criterio, revisión de software, controles aplicables, corrida y evidencia. Dibujar el alta de verificación y la lectura del informe. Registrar qué campos se exigen para cada control.    |
| 3     | [I1-03 · Entorno preparado](#i1-03) · Validación técnica local y workflows principales remotos registrados. | Desde un checkout limpio, construir y levantar web, worker, PostgreSQL y fixture con Docker Compose. Validar una corrida de prueba y recuperar su evidencia tras recrear los contenedores.                                           |
| 4     | [I1-04 · Implementar de punta a punta](#i1-04) · Completada (integrada en `development`, SHAs fijados en manifiesto y re-validada en I1-05). | Ejecutar el caso, mostrar observaciones por obligación, importar una evidencia vinculada al commit e identificar otra que corresponda a una revisión distinta. Mantener reservas como regresión. Registrar duración y gasto externo. |
| 5     | [I1-05 · Revisar la demo y ordenar I2](#i1-05) · Completada ([I1-05_INFORME.md](../iterations/I1-05_INFORME.md)). | Mostrar para cada dimensión qué se ejercitó, qué falta y qué caso permitirá comprobarlo. Priorizar el ensayo E6 y la aceptación ampliada de A3. |

</div>

**Alcance de seguridad.** Desde I1 el informe debe admitir controles y hallazgos de seguridad con procedencia y estado de cobertura. En I2 la demostración del MVP incluye un control ejecutable de autorización, un análisis de dependencias con versión afectada y corregida, y resultados técnicos y funcionales de la misma revisión. Al incorporar después otro atributo o fuente se agrega su caso de aceptación. El resultado de cinco repeticiones del piloto de reservas queda limitado a ese dominio.

**Primer ticket sugerido.** «Como revisor, quiero verificar el mismo cambio a partir de criterios cargados manualmente o tomados de un documento, para obtener resultados comparables y rastrear cada uno hasta su fuente». Antes de elegir framework, el entregable de ese ticket de diseño es una ficha con las dos entradas, una revisión fija y el informe esperado con ejemplos de cobertura parcial.

<a id="i1-03"></a>

## I1-03 · Evidencia de entrada al flujo de producto

La [validación técnica de I1-03](../iterations/I1-03_INFORME.md) registra el smoke de Docker, la recuperación de evidencia tras recrear servicios y la verificación de integridad por ID. El [estado del proyecto](../../PROJECT_STATUS.md) enlaza las ejecuciones remotas de las CI principales. Para la demo de producto, registrar las revisiones de raíz, backend y frontend y adjuntar el ID de la corrida, el criterio, el SHA y el hash del artefacto. Los resultados de esa demo se documentan en I1-04 e I1-05.

<a id="i1-04"></a>

## I1-04 · Implementar y demostrar la primera verificación web

**Estado · Completada (integrada en `development`, fijada en [manifest/components.json](../../manifest/components.json) y re-validada en [I1-05_INFORME.md](../iterations/I1-05_INFORME.md)).** La evidencia original de ejecución local, IDs de corridas, hashes SHA-256, regresión `10/10` de reservas y gasto externo (`USD 0.0000`) se registran en [I1-04_INFORME.md](../iterations/I1-04_INFORME.md).

1.  Implementar el flujo de alta, corrida e informe del [diseño web](../iterations/I1-02_FLUJO_DE_VERIFICACION.md). Fijar el commit, la revisión del criterio, el fixture y las obligaciones antes de encolar la corrida. Conservar el origen de cada criterio.
2.  Conectar el worker con el fixture del [caso del cupón](../iterations/I1-01_PLAN_DE_VERIFICACION.md). Registrar observaciones y evidencias por obligación. Mostrar por separado el estado de la ejecución y el veredicto funcional.
3.  Incorporar la importación de evidencia con revisión identificada y registrar la discrepancia cuando corresponda a otro commit. Conservar reservas como regresión para comprobar que el clasificador funciona con una regla de otro dominio.

### Criterios de cierre

- Desde la web se reproduce la verificación con el criterio ingresado manualmente y con el criterio tomado de un ticket o documento. Con la misma revisión, expectativas y observaciones, los veredictos coinciden y cada corrida conserva su procedencia.
- El caso correcto conserva ARS 9.000 y el criterio aprueba. Si el segundo uso se rechaza y el total baja a ARS 8.000, la corrida termina y el informe muestra la obligación fallida junto con la lectura y el commit probado.
- El informe vincula evidencia compatible con el commit e identifica evidencia de otra revisión como incompatible. Se registra el resultado de la regresión de reservas, la duración de las corridas y el gasto externo observado.

<a id="i1-05"></a>

## I1-05 · Revisar la demo y cerrar el incremento

**Estado · Completada en rama de tarea (`i1-05-revisar-demo-cierre`).** La revisión sobre los SHAs integrados en `development` y el cierre de Iteración 1 se registran en [I1-05_INFORME.md](../iterations/I1-05_INFORME.md) (pendiente únicamente la integración del PR documental a `development`).

- Revisar la demo y documentar el commit, entorno, casos ejecutados, resultados observados y enlaces o referencias a sus evidencias. Registrar incidencias y limitaciones que afecten la reproducción.
- Indicar, para cada dimensión funcional, técnica y de seguridad, qué se ejercitó, qué falta y qué prueba permitirá verificarlo. Preparar para I2 los controles técnicos y de seguridad pendientes, priorizando el ensayo E6 y la aceptación ampliada de A3.

**Criterio de cierre.** Reporte de revisión con evidencia de la demo, alcance comprobado, brechas y próximos casos para I2. Registrar el estado de cada tarea de I1 según lo efectivamente validado.


<a id="i2"></a>

## I2 · Plan del siguiente incremento

El [plan propuesto el 10/12/2026](../iterations/I2_PLAN_DEL_INCREMENTO.md) reúne objetivo, alcance, [tareas](../iterations/I2_PLAN_DEL_INCREMENTO.md#tareas), [casos de aceptación](../iterations/I2_PLAN_DEL_INCREMENTO.md#aceptacion) y [criterios de cierre](../iterations/I2_PLAN_DEL_INCREMENTO.md#cierre). La revisión de I1 aporta la línea de base para la implementación.
