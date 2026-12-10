# A5 · Experimentos, resultados y reproducción

**07/12/2026 · E1 y E2 ejecutados · Resultados disponibles para revisión.** El [protocolo](../quality/BENCHMARKS.md) y las etiquetas se escribieron antes de la primera corrida. Los scripts son material experimental descartable.

## E1 · ¿El oráculo distingue un defecto de una expectativa sin fundamento?

Hipótesis: una expectativa independiente para el límite inclusivo, el rechazo y la conservación de disponibilidad permite identificar dos defectos funcionales diferentes. Método: un coordinador lanzó un fixture HTTP por caso y entregó al verificador la URL y el criterio. El verificador observó la API sin leer el selector de variante ni las etiquetas de referencia. Las expectativas estaban codificadas a mano. El caso ambiguo y el caso sin prueba se identificaron por categorías suministradas: esto ensaya cómo se representan las abstenciones, no detección automática de ambigüedades en lenguaje natural.

| Caso | Esperado y observado en cada ronda | Evidencia destacada |
|---|---|---|
| C01 / C02 | aprobado / aprobado | Control. Acepta tres; rechaza cuatro y conserva diez plazas en los escenarios respectivos. |
| C03 / C04 | fallido / aprobado | La variante de frontera rechaza tres. En la prueba de cuatro rechaza y conserva diez. |
| C05 / C06 | aprobado / fallido | La variante con efecto lateral acepta tres. Con cuatro devuelve rechazo y quedan nueve plazas. |
| C07 / C08 | inconcluso / bloqueado | Ticket sin umbral marcado como ambiguo. En el otro caso el proceso del fixture termina deliberadamente antes de estar disponible. |
| C09 / C10 | inconcluso / no cubierto | Rechazo confirmado con lectura final sin cantidad. Para el último criterio falta un caso diseñado. |

**Observado por ronda:** 2/2 pares defectuosos detectados (TP 2, FN 0). 0/4 pares correctos marcados como defectuosos (FP 0, TN 4). Las diez clasificaciones coincidieron con la etiqueta. Hubo cuatro aprobados, dos fallidos, dos inconclusos, un bloqueado y un no cubierto. En los tres pares de interés para cobertura parcial, C02 y C06 tuvieron 2/2 obligaciones con observación concluyente y C09 tuvo 1/2: total 5/6, incluida la obligación que falló. Un control retrospectivo sobre C06 muestra que mirar solo el resultado de negocio habría dejado pasar ese defecto. Esa observación no constituye un benchmark comparativo entre herramientas.

## E2 · ¿Puede repetirse la conclusión y distinguir el bloqueo?

Cinco rondas, cada una en un proceso nuevo, fixture reiniciado por caso, diez pares por ronda. Coincidieron los diez registros semánticos completos en las cinco rondas, incluidas respuestas, lecturas, assertions y motivos. El caso bloqueado no envió la operación de negocio. Duraciones de las rondas en segundos: 0,4339 / 0,3799 / 0,3751 / 0,3577 / 0,3621. Mediana 0,3751 s para diez pares, incluido el arranque de procesos. Entorno observado: CPython 3.12.16, Linux x86-64, procesador reportado AMD EPYC 9V45. El registro JSON ocupa 45.152 bytes. Cero llamadas a modelos o servicios de pago durante las pruebas. Tiempo de desarrollo, energía y costo del host sin medir.

**Conclusión E1/E2.** El piloto alcanzó los criterios propuestos para este corpus. Cinco repeticiones son cinco observaciones de estabilidad de los mismos diez pares. Dos defectos diseñados por el mismo autor, un dominio sin concurrencia y un evaluador especializado impiden extrapolar precisión o flakiness a otros proyectos. El paso de mayor valor es repetir sobre reglas nuevas sin editar la lógica del evaluador.

## Cómo repetir y auditar

Descomprimir el paquete conservando carpetas. Desde la raíz, ejecutar con Python 3.12, sin dependencias de terceros ni credenciales:

```sh
python experiments/reservas/run.py repeticion.json
python experiments/reservas/compare.py experiments/reservas/observado.json repeticion.json
```

En Windows también puede usarse `py -3.12` en lugar de `python`. Se necesita permiso para abrir un puerto de loopback. Cada fixture usa un puerto asignado por el SO y estado en memoria. El comparador verifica etiquetas, cinco rondas, huellas de los insumos y equivalencia de observaciones. Se extrajo el paquete en un directorio temporal y se repitió el protocolo completo. El comparador confirmó las huellas, las diez etiquetas y las observaciones de las cinco rondas. Las duraciones variaron, como estaba previsto. [Registro original](../../experiments/reservas/observado.json) · [Casos y etiquetas](../../experiments/reservas/cases.json) · [Runner](../../experiments/reservas/run.py) · [Verificador](../../experiments/reservas/verifier.py).

## Ensayo propuesto tras la aclaración de alcance · 08/12/2026

<a id="e6"></a>

**E6 · Informe de calidad de una misma revisión · Pendiente de ejecución.** Hipótesis: el revisor puede distinguir un incumplimiento de negocio, una regresión técnica y una señal de seguridad aun cuando otras comprobaciones pasen. Usar un fixture propio con dos roles ficticios y una operación repetible. Fijar antes las expectativas para permiso, rechazo sin cambio de estado y repetición sin doble efecto. Importar la salida de una suite técnica y un reporte de dependencias de ejemplo con revisión identificada. Reservar también un reporte de otra revisión como control.

Medir coincidencia por obligación, controles sin evidencia y hallazgos atribuidos a la revisión equivocada. Éxito propuesto: cada resultado apunta al criterio o política y a la versión correcta, un resultado favorable no oculta otro adverso y una coincidencia de dependencia conserva su condición de pendiente hasta revisar aplicabilidad. Un reporte de otra revisión debe quedar identificado como tal. E1/E2 siguen siendo evidencia del piloto funcional. E6 verifica la utilidad del informe ampliado y no acredita cobertura integral de ciberseguridad.

## Backlog de ensayos condicionales

| Ensayo / esfuerzo | Pregunta, método y referencia | Criterio propuesto y decisión |
|---|---|---|
| E3 · M | Si se acepta código no confiable, comparar aislamiento en entorno apto. Carga benigna, centinela ficticio, timeout supervisado, registro de residuos. | Acceso denegado, terminación y limpieza comprobadas. Si falla un control, mantener alcance confiable. Aun pasando, el ensayo valida solo controles concretos. |
| E4 · M | Plantilla frente a un modelo sobre el mismo conjunto reservado de tickets claros y ambiguos. Congelar rúbrica y presupuesto antes de llamar. Riesgo de memorizar ejemplos. | Cobertura correcta adicional, cero expectativas críticas inventadas y costo dentro del presupuesto acordado. Medir tokens, costo real y latencia por ticket. |
| E5 · M | Mismo rechazo de API con dos UI, una comunica éxito erróneamente. Probar afirmación visible con runner de navegador y repetir desde limpio. | Detectar UI defectuosa sin señalar el control, conservar evidencia exportable y registrar costo de mantenimiento. Decide si incluir adaptador UI. |

E3 y E5 quedan diseñados para futuras ampliaciones de aislamiento y testing de navegador. E4 queda archivado fuera del roadmap actual. El recorrido web y el alcance defensivo del MVP se evaluarán con E6 y el benchmark ampliado de A3.
