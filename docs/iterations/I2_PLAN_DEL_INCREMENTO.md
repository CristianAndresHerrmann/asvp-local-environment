# I2 · Evaluar una revisión y decidir si cumple

Plan propuesto el 10 de diciembre de 2026 · Ejecución pendiente

Al terminar I2, un desarrollador podrá abrir una revisión desde su proyecto, ver qué obligaciones cumple, qué incumple y qué sigue sin comprobar, y reproducir el hallazgo que fundamenta su decisión. La demostración reunirá en un informe una suite aprobada, un control de negocio o permisos fallido y un aviso de dependencia pendiente de revisión.

<a id="entrada"></a>

## Punto de partida y alcance

**Entrada a implementación.** Recuperar por ID la evidencia del smoke de I1-03 después de recrear los contenedores. Completar I1-04 con las corridas del cupón, la importación por commit y la regresión de reservas. La [revisión y cierre de I1-05](I1-05_INFORME.md) fija los SHAs de partida en `manifest/components.json` (`backend=88153bbb...`, `frontend=ac883d4a...`), las brechas y los casos priorizados que entran en I2. [Trabajo pendiente de I1](../product/ROADMAP.md#i1-04).

**Incluido.** Dos dominios con fixtures propios y datos ficticios, reintento secuencial, una suite técnica del software evaluado, una regla de autorización con dos roles y un análisis de dependencias sobre entradas controladas. La web permitirá revisar y repetir corridas con su procedencia. La CI de ASVP seguirá validando la plataforma en los tres repositorios. Para atribuir una suite al fixture se exigirá un reporte que identifique su propia revisión.

**Límite del incremento.** Se conserva Laravel, React con Inertia, PostgreSQL, worker y ejecución en Docker. Los roles del ensayo pertenecen al fixture. La gestión multiusuario de ASVP, los conectores automáticos, el análisis general de código, la ejecución de repositorios ajenos, los servicios de IA y el despliegue público quedan fuera de I2. [Arquitectura acordada](../architecture/DECISIONS.md#d-05-stack) · [MVP candidato](../product/MVP_DEFINITION.md).

<a id="tareas"></a>

## Tareas y dependencias

Orden propuesto para una persona. Cada tarea deja un entregable que se puede revisar por separado. I2-02, I2-03 e I2-04 comparten el contrato de I2-01.

<div class="table-wrap">

| Tarea                                    | Trabajo y dependencia                                                                                                                                                                                                            | Evidencia para darla por terminada                                                                                                                                                              |
|------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| I2-01 · Fijar el protocolo               | A partir de la demo de I1, versionar el inventario de obligaciones, el estado inicial, las variantes, los resultados esperados y la observación decisiva de cada caso. Reservar las etiquetas en el coordinador.                 | **Congelado en rama `i2-01-fijar-protocolo`:** [I2-01_PROTOCOLO.md](I2-01_PROTOCOLO.md), [`protocol-manifest.json`](../../experiments/i2/protocol-manifest.json), [`obligations.json`](../../experiments/i2/obligations.json), [`cases.json`](../../experiments/i2/cases.json) y 3 contratos JSON Schema validados en Docker. |
| I2-02 · Suite y reintento                | Con el manifiesto, ejecutar una suite conocida del fixture en contenedor y reutilizar la importación de I1. Repetir el cupón sobre el mismo pedido.                                                                              | Reporte de suite con revisión, comando y resultados por caso. Las dos solicitudes y las dos lecturas del pedido se pueden abrir incluso si la suite aprueba y el total final falla.             |
| I2-03 · Autorización                     | Definir una operación sobre un recurso ficticio y ejecutar la matriz supervisor/usuario ordinario desde estados iniciales independientes. Incluir un control correcto y una variante controlada que incumple la política.        | Por rol, conservar política y revisión, resultado de negocio y lecturas anterior y posterior. El informe identifica exactamente la obligación incumplida.                                       |
| I2-04 · Dependencias                     | Preparar dos revisiones de un lockfile de prueba, una afectada por un aviso público y otra con su corrección. Fijar analizador y fuente de avisos. Analizar el lockfile como dato.                                               | Dos reportes reproducibles con paquete, versión, aviso, herramienta y versión o fecha de la base. El aviso del control afectado conserva su estado de aplicabilidad hasta la revisión.          |
| I2-05 · Diseñar e integrar el informe E6 | Prototipar el informe con los ejemplos de I2-01. Con I2-02 a I2-04, reunir resultados por proyecto y SHA, aislar reportes de otra revisión y enlazar evidencia desde cada obligación. Exportar informe y manifiesto versionados. | Prototipo de referencia, registro de la prueba de lectura, demostración desde la web, artefactos legibles y procesables y referencias al primer intento. Una nueva corrida recibe su propio ID. |
| I2-06 · Evaluar y decidir                | Con el informe integrado, ejecutar A3 ampliado desde un checkout limpio, repetir los casos y compararlos con una revisión manual del mismo conjunto.                                                                             | Acta con esperados y observados, denominadores, divergencias, tiempo, almacenamiento, gasto externo y decisión por dimensión. Las brechas vuelven al backlog con un caso para verificarlas.     |

</div>

<a id="ux-ui"></a>

## Prototipo y prueba de lectura del informe

**Flujo propuesto.** Empezar en v0 con el [boceto de I1](I1-02_FLUJO_DE_VERIFICACION.md#informe) y los datos ficticios de I2-01. Preparar dos vistas conectadas: el resumen del commit y el detalle de una obligación con su evidencia. El diseño puede avanzar mientras se implementan los controles.

Para revisar el prototipo alcanza con conservar la versión elegida y el recorrido entre las vistas. Si conviene anotar decisiones, ajustar componentes o comparar variantes, Figma es un destino posible. La elección queda abierta. El frontend del producto se implementa en React con TypeScript e Inertia.

**Prueba de lectura propuesta para I2-05.** Mostrar una suite aprobada, una operación denegada que igualmente modificó el recurso y un aviso de dependencia pendiente de revisión. Comprobar si, desde el resumen, el revisor puede identificar el commit y la obligación fallida, abrir los valores anterior y posterior y distinguir el aviso pendiente. Registrar dónde dudó y qué se ajustó. Si el recorrido lo hace el propio autor, consignarlo como revisión de diseño.

<a id="aceptacion"></a>

## Casos de aceptación

La tabla fija expectativas del plan. Los IDs de corrida, valores observados y enlaces a artefactos se completan durante la ejecución. [Requerimientos](../product/REQUIREMENTS.md) · [Protocolo A3](../quality/BENCHMARKS.md) · [Ensayo E6](../discovery/EXPERIMENTS.md#e6).

<div class="table-wrap">

| Caso y trazabilidad                                         | Qué debe poder comprobar el revisor                                                                                                                                                                                                                                            |
|-------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| A · Dos dominios y dos fuentes · RF-01 a RF-03, RNF-06      | Las etiquetas de reservas se conservan al añadir cupones sin editar el clasificador central. Para el mismo commit y obligaciones, las entradas manual y documental dan las mismas observaciones y veredictos. Ambas conservan su fuente.                                       |
| B · Reintento con suite aprobada · RF-08, RF-09             | Sobre ARS 10.000, el primer uso del cupón deja ARS 9.000. El segundo se rechaza. Si conserva ARS 9.000, pasan cuatro obligaciones. Si deja ARS 8.000, falla CUP-01.4 y se pueden consultar las dos lecturas aunque la suite apruebe.                                           |
| C · Permisos · RF-02, RF-10                                 | El supervisor puede realizar la operación y se observa el cambio previsto. El usuario ordinario recibe un rechazo y el recurso conserva su valor. En la variante con rechazo y modificación, falla la obligación de conservación.                                              |
| D · Aviso conocido · RF-10                                  | El aviso acordado aparece en el lockfile afectado y está ausente en el corregido al usar la misma base. Cada reporte queda asociado a su revisión. Si la fuente requerida no está disponible, se registra el bloqueo y su causa.                                               |
| E · Atribución y cobertura · RF-05, RF-08, RF-12            | El reporte de otro SHA queda identificado como incompatible y aporta cero obligaciones cubiertas a la revisión actual. Una lectura decisiva ausente queda inconclusa, una precondición de ejecución fallida queda bloqueada y un control sin ejecutar figura como no cubierto. |
| F · Historial y reproducción · RF-04, RF-06, RNF-02, RNF-04 | Desde el proyecto se abre el informe, se descarga su manifiesto y se recupera el primer intento. Repetir desde limpio con las mismas entradas conserva el juicio por obligación. Cambiar el criterio crea una revisión diferenciada.                                           |

</div>

<a id="cierre"></a>

## Medición y criterios de cierre

1.  **Exactitud y cobertura.** Comparar los casos A–F con las etiquetas congeladas. Para aceptar, todos los controles etiquetados deben coincidir, todos los defectos sembrados deben producir la señal prevista y debe haber cero atribuciones a un commit incorrecto. Por dimensión, publicar TP, FN, FP, TN cuando correspondan, abstenciones por causa y obligaciones con observación concluyente sobre el total previsto. Un fallo demostrado cuenta como cubierto.
2.  **Reproducibilidad.** Ejecutar cinco rondas limpias de los casos determinísticos, reiniciando los datos entre casos. Comparar obligaciones, valores, motivos y veredictos, excluyendo IDs y tiempos. Preservar el primer intento y cualquier divergencia. Una discrepancia semántica deja abierta la condición de reproducibilidad.
3.  **Operación y costo.** Adjuntar instrucciones Docker, revisiones exactas y reportes de CI por repositorio para la combinación evaluada. Registrar por separado minutos de preparación y revisión manual, duración de la corrida, bytes de artefactos y gasto externo observado. El recorrido base debe completarse sin servicios pagos. El tiempo manual servirá como referencia inicial para un único operador.
4.  **Decisión de salida.** Para cada caso, el acta enlaza criterio, prueba, esperado, observado, veredicto y artefacto. Si ASVP identifica correctamente un defecto sembrado, el criterio del fixture falla y el caso de aceptación de ASVP aprueba. Un defecto omitido, un falso positivo o una prueba obligatoria sin evidencia deja pendiente la dimensión y el cierre del MVP candidato. Registrar el siguiente caso y la condición para repetirlo.

**Primera acción de I2.** Completada en rama de tarea `i2-01-fijar-protocolo` mediante [I2-01_PROTOCOLO.md](I2-01_PROTOCOLO.md) y [`experiments/i2/protocol-manifest.json`](../../experiments/i2/protocol-manifest.json), construidos sobre la [ficha del cupón](I1-01_PLAN_DE_VERIFICACION.md), el [corpus de reservas](../quality/BENCHMARKS.md) y la línea de base fijada en [I1-05_INFORME.md](I1-05_INFORME.md#6-preparación-para-i2--priorización-de-e6-y-a3-ampliado). Sigue `I2-02` (suite técnica ejecutable y reintento secuencial).
