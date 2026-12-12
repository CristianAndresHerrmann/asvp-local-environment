---
name: asvp-review-code
description: Revisa diffs o PR de ASVP para detectar regresiones, errores de diseño y problemas de mantenibilidad. Usá esta skill para una revisión técnica del código frente a contratos, requisitos y convenciones existentes.
---

# Revisar código

1. Leé `AGENTS.md`, la tarea y sus criterios. Identificá explícitamente base, revisión candidata y repos afectados. Leé los puntos de entrada y callers del diff para entender qué comportamiento depende del cambio.
2. Priorizá hallazgos accionables en corrección, persistencia, migraciones, contratos backend/frontend, consistencia del worker, CI y trazabilidad. En validaciones de seguridad defensiva, revisá políticas, permisos, manejo de secretos y tratamiento de entradas con evidencia del código o controles previstos.
3. Buscá regresiones para datos existentes, fallos parciales, retries y concurrencia cuando el diff toque esas rutas. Contrastá cada supuesto con código, contrato o una comprobación acotada. Diferenciá defectos observados de hipótesis y preferencias de estilo.
4. Entregá hallazgos por impacto con ruta y línea, condición que activa el problema, efecto y corrección mínima sugerida. Revisá en modo lectura salvo que la tarea también autorice correcciones. Para certificar criterios de negocio mediante ejecución, aplicá el procedimiento de `asvp-verify-acceptance`.

Si no hay hallazgos confirmados, informá qué revisaste y qué verificaciones siguen pendientes.
