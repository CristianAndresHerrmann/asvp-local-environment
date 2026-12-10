# I1-02 · Diseño del flujo de verificación web

Diseño validado para pasar a la selección del stack. Los bocetos usan datos ilustrativos de [I1-01](I1-01_PLAN_DE_VERIFICACION.md).

[Alta de verificación](#alta) · [Informe](#informe) · [Campos y reglas](#datos) · [Validación de cierre](#cierre)

<a id="alta"></a>

## Alta de verificación

Desde Proyectos, el revisor crea o selecciona uno. Abre Nueva verificación, carga el criterio, fija la revisión y confirma los controles. Al ejecutar, la pantalla muestra la corrida y lleva al informe cuando termina. El historial del proyecto permite volver a cualquier corrida.

<div class="section wire" aria-label="Boceto del alta con datos de ejemplo">

### Nueva verificación

Proyecto  
Comercio de prueba

Origen del criterio  
Entrada manual o ticket/documento. En este ejemplo, ticket demo CUP-01, revisión 1.

Criterio confirmado  
CUP-01 · Primer uso aceptado con total ARS 9.000. Segundo uso rechazado con total ARS 9.000.

Obligaciones verificables  
CUP-01.1 Primera aplicación · CUP-01.2 Total inicial · CUP-01.3 Segundo intento · CUP-01.4 Total final.

Revisión y entorno  
Repositorio del fixture propio · Commit resuelto · Fixture y datos versionados · Perfil local.

Controles  
Cupón secuencial seleccionado. Suite técnica, autorización y dependencias registradas en el alcance con cobertura pendiente.

**Acción prevista** · Ejecutar verificación

</div>

Al elegir entrada manual, aparecen texto y confirmación del revisor. Al elegir ticket/documento, aparecen referencia, revisión de la fuente y fragmento. En ambos casos el revisor confirma las obligaciones antes de ejecutar. Una PR o rama puede ayudar a localizar la revisión. El formulario verifica el commit resuelto junto con el repositorio y lo fija en la corrida.

Un borrador puede guardarse incompleto. Si falta el criterio confirmado, la interfaz indica qué hay que aclarar y bloquea el lanzamiento de ese control. Si otro control está listo, puede lanzarse con la brecha visible. Si falla la preparación después de lanzar, el informe registra la corrida bloqueada y su causa.

<a id="informe"></a>

## Informe de verificación

<div class="section wire" aria-label="Boceto del informe con el caso de rechazo con efecto indebido">

### CUP-01 · Rechazo con efecto indebido

**Resultado del criterio · Fallido** · 3 de 4 obligaciones aprobadas. Ejemplo de diseño.

La cabecera de una corrida real muestra proyecto, ID de corrida, repositorio y commit, perfil y versión de fixture/datos. El detalle muestra la fuente y revisión del criterio, el revisor y el estado de ejecución.

<div class="table-scroll">

| Obligación                               | Esperado                           | Observado | Veredicto | Evidencia de ejemplo                          |
|------------------------------------------|------------------------------------|-----------|-----------|-----------------------------------------------|
| CUP-01.1 · Primera aplicación            | Aceptada                           | Aceptada  | Aprobado  | [Primera solicitud](#e1)                      |
| CUP-01.2 · Total inicial con descuento   | ARS 9.000                          | ARS 9.000 | Aprobado  | [Primera lectura](#e2)                        |
| CUP-01.3 · Segundo intento               | Rechazado                          | Rechazado | Aprobado  | [Segunda solicitud](#e3)                      |
| CUP-01.4 · Total tras el segundo intento | ARS 9.000, igual al total anterior | ARS 8.000 | Fallido   | [Primera lectura](#e2) y [lectura final](#e4) |

</div>

<a id="e1"></a>

Evidencia 1 · Primera solicitud

Pedido de ejemplo P-01. Operación completada. Resultado de negocio aceptado.

<a id="e2"></a>

Evidencia 2 · Primera lectura

Pedido P-01, después de la primera operación. Total ARS 9.000.

<a id="e3"></a>

Evidencia 3 · Segunda solicitud

Mismo pedido y cupón. Operación completada. Resultado de negocio rechazado.

<a id="e4"></a>

Evidencia 4 · Lectura final

Pedido P-01, después del intento rechazado. Total ARS 8.000.

#### Cobertura de la revisión

- Funcional y robustez ante reintento secuencial · Cubierto, con fallo en el estado final.
- Suite técnica · No cubierta, pendiente de evidencia para el commit.
- Autorización y dependencias · No cubiertas, pendientes de evidencia para el commit.

Desde el informe se puede consultar la configuración fijada y preparar una nueva corrida con ella. Cambiar el commit o el criterio crea una nueva corrida con referencias propias.

</div>

<a id="datos"></a>

## Campos y reglas

<div class="table-scroll">

| Registro            | Campos obligatorios                                                                                                                                                                                                                                                        |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Proyecto            | ID y nombre. Repositorio identificado al asociar una revisión.                                                                                                                                                                                                             |
| Criterio versionado | ID, revisión, texto, origen, obligaciones con resultado esperado y revisor que confirma. Ticket/documento requiere referencia, versión o copia identificable y fragmento. Manual requiere el texto registrado en la web. Un cambio en la expectativa genera otra revisión. |
| Revisión y entorno  | Proyecto, repositorio, commit exacto y perfil si hay ejecución. Para el fixture local, versión del fixture y versión de los datos.                                                                                                                                         |
| Corrida             | ID, proyecto, revisión de software, revisiones de los criterios, controles seleccionados y configuración fijada. Registrar estado, inicio, fin al concluir y motivo si se bloquea.                                                                                         |
| Evidencia           | ID, corrida y control, revisión del software, origen, observación o referencia al artefacto y momento de captura. Vincular cada observación con las obligaciones que respalda. Los reportes importados requieren además identificar herramienta y alcance.                 |

</div>

<div class="table-scroll">

| Control                                                     | Requisitos para evaluar                                                                                                               | Evidencia mínima                                                                                                                          |
|-------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| Cupón secuencial · I1                                       | Criterio confirmado, commit, perfil local, versiones del fixture y de los datos, pedido elegible, cupón, actor y cuatro expectativas. | Dos resultados de solicitud y dos lecturas del mismo pedido en el orden previsto.                                                         |
| Suite técnica · Importación en I1, ejecución conjunta en I2 | Suite y alcance, commit y referencia del reporte.                                                                                     | Reporte con resultados y revisión verificable. Si difiere del commit evaluado, mostrar la discrepancia y mantener la cobertura pendiente. |
| Autorización · I2                                           | Criterio de permiso versionado, rol de prueba, operación, recurso y efecto permitido o prohibido.                                     | Resultado y estado observado para cada rol probado, asociados al commit.                                                                  |
| Dependencias · I2                                           | Commit, manifiesto o archivo de bloqueo, herramienta y fuente de avisos identificadas.                                                | Reporte con alcance y, cuando haya hallazgo, paquete, versión, referencia del aviso y versión corregida si existe.                        |

</div>

La cobertura indica si se llegó a observar el control. Una obligación es aprobada o fallida cuando hay evidencia concluyente, e inconclusa si falta una observación decisiva. Un control planificado sin prueba o sin evidencia válida para la revisión figura como no cubierto. «Bloqueada» describe la corrida cuando falla una precondición para ejecutarla.

Si falla la primera aplicación, se registra el fallo y las obligaciones que dependen de una primera aplicación válida quedan bloqueadas por esa precondición. El criterio completo aprueba cuando se acreditan todas sus obligaciones y falla en cuanto se demuestra que alguna se incumplió. Si falta una obligación y las observadas aprueban, queda inconcluso.

Para comparar las dos entradas se fijan el mismo software, entorno y obligaciones. Se comparan expectativas, observaciones, veredictos y cobertura. Cada corrida conserva sus propias referencias de procedencia, identificadores y tiempos.

<a id="cierre"></a>

## Validación de cierre

<div class="table-scroll">

| Condición del roadmap                                                                         | Comprobación del diseño                                                                                           |
|-----------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------|
| Documentar proyecto, fuente y versión del criterio, revisión, controles, corrida y evidencia. | Conforme. El alta fija las entradas y el esquema del informe conserva sus referencias.                            |
| Dibujar el alta y la lectura del informe.                                                     | Conforme. Los dos bocetos recorren el mismo caso. El informe permite abrir las cuatro observaciones.              |
| Indicar los campos exigidos por control.                                                      | Conforme. Se detallan los requisitos y evidencias para funcionalidad, suite técnica, autorización y dependencias. |

</div>

Comprobación de escritorio con I1-01. El control correcto produce cuatro aprobaciones. El rechazo con total de ARS 8.000 produce tres aprobaciones y un fallo. Sin la lectura final, la cuarta obligación queda inconclusa. Se recorrieron además el criterio sin confirmar, el fixture indisponible, la evidencia de otro commit y el control de seguridad sin evidencia.

**Cierre de I1-02 · Cumplido en diseño.** Sigue I1-03, preparación y validación del entorno local según la [arquitectura acordada](../architecture/DECISIONS.md#d-05-stack). Las ejecuciones y mediciones pertenecen a las tareas de implementación.
