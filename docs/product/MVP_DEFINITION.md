# A6 · MVP candidato de la plataforma web

**Propuesta revisable · 08/12/2026.** El producto mínimo debe permitir a un desarrollador revisar una funcionalidad de su proyecto desde una interfaz web y tomar una decisión fundada sobre la versión evaluada. La forma del producto está acordada. El detalle de los requerimientos evolucionará con los ensayos.

| Parte del recorrido | Mínimo propuesto | Alternativa posterior |
|---|---|---|
| Crear la verificación | Proyecto, ticket/documento o criterio manual, revisión exacta de un repositorio o artefacto propio y fixture confiable. PR opcional. | Importar automáticamente desde el gestor y el proveedor Git elegidos. |
| Validar la funcionalidad y el código | Escenario ejecutable, test de robustez e importación de resultados de una suite técnica para la misma versión. | Más runners, escenarios E2E y selección por impacto cuando aporten información nueva. |
| Evaluar seguridad | Control de autorización por rol y análisis o importación trazable de avisos de dependencias con fuente y versión. | Añadir análisis estático del código y de configuraciones priorizados por el riesgo del proyecto. |
| Revisar y repetir | Informe web con resultados por obligación, código y seguridad, evidencia, cobertura pendiente y opción de reproducir una corrida. | Integración CI, historial avanzado, colaboración y ejecución remota. |

**Validación de salida.** Ejecutar el [benchmark ampliado de A3](../quality/BENCHMARKS.md) en dos dominios, con controles etiquetados, una revisión desalineada y un recorrido web completo. Las pruebas previas de reservas cubren solo el primer dominio. La plataforma debe poder reportar una suite verde junto con un control de permisos fallido o un aviso de dependencia pendiente de revisión.

**Costo y dependencias.** Empezar local, con cargas propias, datos ficticios y herramientas sin suscripción obligatoria. El presupuesto objetivo del piloto web es cero gasto externo incremental; medir por separado hardware existente, almacenamiento y tiempo de mantenimiento. Servicios de IA, despliegue público y conectores SaaS quedan fuera del primer alcance. La elección de stack y los umbrales de aceptación se revisan al diseñar el incremento. [A4](../discovery/TECHNICAL_EXPLORATION.md) · [Roadmap](ROADMAP.md)
