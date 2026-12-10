# A6 · Viabilidad y riesgos

**07/12/2026 · Juicio de discovery para revisión.** La ejecución de E1/E2 confirma que una sola persona puede montar un benchmark de API local, inyectar dos defectos conocidos y conservar evidencia de los resultados. La viabilidad del piloto está observada. La viabilidad de una CLI reutilizable para varios dominios es condicional a generalizar los oráculos y la configuración del fixture.

| Dimensión | Base disponible | Conclusión y próxima verificación |
|---|---|---|
| Técnica | HTTP local, dos obligaciones y lectura de estado. Cinco rondas idénticas. | Suficiente para explorar un primer incremento API. Probar un segundo dominio y una regla distinta antes de elegir el modelo de especificación. |
| Operativa individual | Scripts pequeños, sin cuentas, runtime estándar, datos ficticios reinicializados. | Baja dependencia externa para el piloto. El costo dominante esperado en el MVP es escribir criterios y mantener fixtures. Medir minutos por nuevo escenario y por diagnóstico. |
| Económica | Cero llamadas de inferencia del verificador, cero servicios pagos invocados por el piloto, JSON de 45.152 bytes por cinco rondas. | Estimación ilustrativa: mil paquetes del mismo tamaño ocuparían unos 45 MB decimales antes de comprimir. No extrapolar a videos o trazas. Energía, hardware y horas de trabajo tienen costo no medido. |
| Datos y validación | Un autor preparó los casos, las etiquetas y la implementación experimental. | Permite evaluar casos controlados sin clientes. Reservar un corpus antes de modificar el evaluador para reducir sesgo. |
| Comercial | Se identificaron ofertas pagas, funciones comparables y opciones locales. | Hay sustitutos. Demanda, ahorro neto y disposición a pagar permanecen como hipótesis. La validación técnica puede continuar sin ventas. |

## Registro inicial

P e I estiman probabilidad e impacto en baja/media/alta. La prioridad refleja consecuencias para la validez del veredicto y la autonomía, sin atribuir frecuencias medidas. El responsable de seguimiento es el desarrollador del proyecto.

| ID | Riesgo y causa | P / I / prioridad | Mitigación y señal de control | Estado |
|---|---|---|---|---|
| R1 | Oráculo circular: se deriva la expectativa del código o se la suaviza tras un fallo. | Alta / alta / crítica | Congelar referencia por obligación, conservar intentos, revisar cambios de expectativa. Inyectar defecto que un test débil pasaría por alto. | Mitigación parcial en E1. |
| R2 | Atribución errónea del efecto lateral por concurrencia o lectura desactualizada. | Media / alta / alta | Fixture exclusivo, observación del mismo recurso, condición explícita de finalización. Agregar actualización diferida y control con segundo escritor. | Controlado solo en fixture sincrónico. |
| R3 | Confundir caída del fixture y defecto funcional. | Media / alta / alta | Separar preparación y operación, registrar la última observación válida. Inyectar caída antes y después del envío. | Bloqueo previo ensayado en E2. |
| R4 | Excelente resultado en corpus conocido y mala transferencia. | Alta / alta / crítica | Congelar tickets y variantes de otro dominio, separar etiquetas de entradas y contar omisiones/abstenciones. | Abierto; prioridad del siguiente incremento. |
| R5 | Código ajeno, red o secretos fuera del alcance de confianza previsto. | Media si se amplía / alta / crítica | Mantener modo local confiable, acciones acotadas y datos ficticios. Antes de ampliar, modelo de amenazas, evaluación de aislamiento y E3. | Alcance restringido; aislamiento no validado. |
| R6 | Agente inventa una obligación o interpreta texto observado como instrucción. | Media / alta / alta | Salida con esquema, procedencia obligatoria, abstención, herramientas restringidas y aprobación de cambios de oráculo. | Diferido junto con E4. |
| R7 | Sobrecarga para una persona por dashboard, workers o múltiples repositorios. | Alta / media / alta | Mantener un único flujo web local, formato exportable y raíz de coordinación. Extraer un componente solo por necesidad operativa demostrable. | Propuesta de alcance. |
| R8 | Costo variable de inferencia y almacenamiento o dependencia del proveedor. | Media / media / media | Presupuesto antes de cada ensayo, límites por corrida, retención y exportación. Medir consumo efectivo en la misma carga. | Gasto de inferencia del piloto nulo; futuro abierto. |
| R9 | Un reporte expone datos de la aplicación. | Media / alta / alta | Datos ficticios y lista permitida de campos de evidencia. Probar redacción con valores centinela antes de integrar apps reales. | Abierto para el producto. |
| R10 | Duplicar una capacidad existente sin ahorrar trabajo al revisor. | Media / media / media | Comparar con un test manual y reporter existente usando tiempo de autoría y de reproducción. | Demanda y diferenciación sin validar. |

**Decisión informada:** el primer incremento web con verificación local de API presenta el menor número de dependencias para el primer incremento. Si no puede incorporar nuevas reglas sin cambios sustanciales de código, reducir alcance a una capa de reporte y trazabilidad sobre runners existentes. [MVP](../product/MVP_DEFINITION.md) · [Resultados](EXPERIMENTS.md)
