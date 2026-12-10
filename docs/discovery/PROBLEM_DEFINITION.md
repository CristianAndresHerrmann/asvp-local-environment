# Definición del problema y del dominio

**Autonomous Software Verification Platform · Iteración 0 · A1 · Alcance actualizado el 8 de diciembre de 2026**

## 1. ¿Qué decisión debe poder tomar el revisor?

Ante una versión concreta de una aplicación y un criterio de aceptación, quien revisa un cambio necesita determinar qué parte del comportamiento esperado se comprobó, en qué condiciones y con qué evidencia. El problema aparece tanto al aceptar una implementación nueva como al revisar una regresión o el trabajo de un agente de programación. Una suite puede estar en verde y cubrir únicamente la respuesta inmediata de una operación cuya regla exige, además, preservar un estado.

Proponemos como unidad de verificación **un criterio, una versión de la aplicación y un escenario con precondiciones declaradas**. El revisor podrá aceptar el comportamiento comprobado, investigar una contradicción, pedir precisión sobre la regla o repetir la prueba cuando se restablezca una dependencia. La decisión de integrar un cambio completo sigue en manos del responsable.

**Fundamento técnico.** Barr et al. describen el *test oracle problem*, la dificultad de distinguir una conducta correcta de una incorrecta ante una entrada. El syllabus de ISTQB vincula la base de prueba con los casos y resultados para evaluar cobertura. Aplicado a este proyecto, eso exige conservar tanto el origen de la expectativa como la observación que permite compararla. [Barr et al., IEEE TSE, 2015](https://doi.org/10.1109/TSE.2014.2372785) · [ISTQB CTFL v4.0.1, §§ 1.4.1 y 1.4.4](https://www.istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf). Consulta del 07/12/2026.

**Hipótesis de producto.** Un desarrollador que revisa su propio cambio o una implementación generada por un agente podría ahorrar tiempo si recibe la expectativa, el contraejemplo y la forma de reproducirlo en un mismo informe. El ahorro de tiempo, la frecuencia del problema y la disposición a pagar permanecen sin medir.

## 2. Actores, entradas y límites

| Rol | Qué aporta o recibe | Decisión bajo su responsabilidad |
|---|---|---|
| Responsable del requisito | Regla versionada, ejemplos aceptados y aclaraciones | Define qué comportamiento cuenta como correcto y resuelve contradicciones. |
| Autor de la implementación | Versión ejecutable e instrucciones para ponerla en condiciones de prueba | Investiga y corrige la causa de una discrepancia. |
| Revisor del cambio | Correspondencia entre criterio, escenario, evidencia y aspectos pendientes | Decide si la evidencia alcanza para aceptar el cambio. |
| Verificador | Recibe criterio, versión objetivo, fixture y medios de observación autorizados | Ejecuta el escenario, compara y explica el alcance del veredicto. |

En un proyecto individual, la misma persona puede ocupar los tres primeros roles. La independencia se obtiene fijando la expectativa desde una fuente identificada antes de evaluar la variante. Leer el código puede ayudar a localizar una interfaz o diagnosticar un fallo. Si una regla se reconstruye únicamente leyendo la implementación, queda como hipótesis por confirmar con quien define el requisito.

El problema de producto abarca la verificación de requisitos, completitud funcional, robustez técnica, seguridad de la aplicación y demás atributos de calidad pertinentes. La unidad criterio–versión–escenario también admite una regla de permisos, un objetivo de rendimiento o una condición de recuperación. Para un hallazgo estático se agrega la referencia al componente y a la regla o aviso que lo originó. El piloto inicial se limitó al **comportamiento funcional observable** de una API y sus efectos laterales. El informe debe identificar el criterio y su versión, la versión evaluada, el escenario y sus datos, el resultado esperado, lo observado, el veredicto y la información para repetirlo. Quedan fuera de la conclusión la intención de negocio no documentada, la aceptación global del producto y las propiedades que el escenario no ejercita. La API de reservas funciona como material de discovery. El canal de interacción del producto queda abierto.

## 3. Caso guía y contraejemplos

**Fuente del caso claro:** el criterio de reservas del [plan aprobado](DISCOVERY_PLAN.md). Se admiten solicitudes de hasta tres plazas inclusive. Una solicitud de cuatro plazas debe rechazarse y conservar la disponibilidad. Como condiciones del ejemplo se propone partir de diez plazas, sin operaciones concurrentes, reiniciar antes de cada escenario y consultar el estado final una vez completada la operación. El contrato del fixture deberá precisar cómo se observa aceptación o rechazo y en qué momento puede leerse el estado definitivo. El criterio todavía permite distintos códigos HTTP.

Los valores de la tabla ilustran cómo razonar sobre futuras corridas. No se ejecutaron pruebas en A1.

| Escenario | Expectativa y fuente | Observación ilustrativa | Conclusión justificada y límite |
|---|---|---|---|
| S1 · Tres plazas | El criterio permite tres inclusive, con capacidad suficiente. | El servicio acepta tres. | Aprobado para el límite inclusivo en este escenario. Rechazar tres en las mismas condiciones lo haría fallido. |
| S2 · Cuatro plazas, estado conservado | El criterio exige rechazo y conservación de disponibilidad. | Solicitud de cuatro rechazada. Lecturas confiables antes y después: 10 y 10. | Ambas obligaciones aprobadas para este intento. |
| S3 · Rechazo con efecto lateral | Mismo criterio y precondiciones que S2. | Solicitud rechazada. Disponibilidad de 10 a 9. | Rechazo aprobado, conservación fallida. La operación contradice el criterio aunque su respuesta sea la esperada. La causa queda por investigar. |
| S4 · Ticket ambiguo | El único ticket disponible para este ejercicio dice «limitar las reservas grandes». | Se puede observar qué pasa al pedir cuatro. Falta definir umbral, inclusividad y efecto esperado. | Inconcluso. Pedir al responsable que precise la regla. Importar el límite de S1 cambiaría la fuente que este caso pone a prueba. |
| S5 · Entorno indisponible | Rige el criterio claro. El fixture debe estar iniciado con diez plazas. | Falla la preparación del fixture antes de enviar la solicitud. | Bloqueado. Registrar la causa de preparación y repetir. Una falla de la aplicación después de recibir la solicitud requeriría otro análisis. |
| S6 · Evidencia parcial | Rige el criterio claro y se intentan comprobar ambas obligaciones. | Se observa rechazo, pero la interfaz disponible no permite determinar el estado final. | Rechazo aprobado, conservación inconclusa. Si nunca se diseñó un check para conservación, ese aspecto figura como no cubierto. |

**Evidencia mínima para reproducir S3.** Vincular el texto y versión del criterio con el identificador de la prueba, la versión objetivo y la del fixture. Guardar preparación, solicitud saneada, respuesta y ambas lecturas de disponibilidad asociadas al mismo recurso y corrida. Registrar la comparación esperada (después = antes), los valores obtenidos, la condición que habilita la lectura final y los pasos de reinicio y repetición. Si hubo otro escritor o una lectura potencialmente desactualizada, investigar antes de atribuir el cambio de estado a la solicitud.

## 4. Glosario operativo

| Término | Uso en el proyecto |
|---|---|
| Requisito | Necesidad o regla atribuible a una fuente que tiene autoridad para definirla. |
| Criterio de aceptación | Condición específica con la cual evaluar si se satisface un aspecto del requisito. Un criterio puede contener varias obligaciones. |
| Oráculo de prueba | Regla o mecanismo que permite decidir qué resultados son aceptables ante una entrada y unas precondiciones. Puede establecer una relación, como conservar la disponibilidad. |
| Assertion | Comparación ejecutable que implementa una parte del oráculo. Puede estar mal formulada aunque el runner la ejecute correctamente. |
| Sistema bajo prueba y fixture | El primero es la versión cuya conducta se evalúa. El segundo reúne los datos, recursos y estado necesarios para ejercitarla bajo condiciones conocidas. |
| Observación | Valor o evento efectivamente obtenido en una ejecución, por ejemplo, una lectura de disponibilidad. |
| Evidencia | Observaciones y contexto preservados que permiten revisar una afirmación concreta y relacionarla con el criterio y la corrida. |
| Veredicto | Clasificación fundamentada para la unidad evaluada. Se conservan los resultados parciales cuando un criterio tiene varias obligaciones. |
| Cobertura de criterios | Relación entre las obligaciones identificadas y las que tienen una prueba que realmente las ejercita. Tener un caso diseñado y haberlo ejecutado son hechos distintos. |

## 5. Resultado de A1 y cuestiones abiertas

Quedaron delimitados los actores, la decisión, el oráculo y la evidencia para los tres tipos de caso previstos en el plan. Para el piloto proponemos conservar el resultado por obligación, de modo que una comprobación exitosa del rechazo nunca oculte una contradicción o falta de evidencia sobre el estado. Esta propuesta puede evaluarse sin elegir un framework.

| Destino | Pregunta abierta que A1 permite llevar a la siguiente actividad |
|---|---|
| A2 · Antecedentes | ¿Qué herramientas permiten fijar la expectativa por separado, verificar efectos posteriores y exportar el vínculo entre criterio, assertion y evidencia? Contrastar esas capacidades con ejemplos documentados. |
| A3 · Benchmark | ¿Cómo etiquetar por adelantado el error en el límite, el efecto lateral, el ticket ambiguo y el bloqueo? Definir qué cuenta como detección u omisión en el par criterio–variante sin perder los resultados parciales. |
| E1 y E2 · Ensayos futuros | ¿El verificador sostiene estas distinciones sobre variantes conocidas y repeticiones desde estado limpio? Medirlo cuando se disponga del protocolo de A3. |

El alcance del MVP, las tecnologías y las decisiones arquitectónicas siguen pendientes. El [estado del proyecto](../../PROJECT_STATUS.md) indica cómo retomar el discovery.
