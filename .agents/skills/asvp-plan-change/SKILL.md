---
name: asvp-plan-change
description: Planifica una tarea o incremento de ASVP antes de editar. Usá esta skill para convertir alcance y criterios confirmados en una secuencia de cambios por repositorio, con validación y evidencia de cierre.
---

# Planificar un cambio

1. Leé `AGENTS.md`, la tarea, sus criterios y las decisiones aplicables. Revisá el estado Git de la raíz y de cada componente afectado, el manifiesto y los puntos de entrada reales. Si una ambigüedad cambia la aceptación, usá el procedimiento de `asvp-refine-requirements` para preparar esa aclaración.
2. Definí el menor recorrido que permite demostrar el objetivo. Indicá qué repos y contratos toca, en qué orden, qué código o fixture se reutiliza y qué queda pendiente de una decisión. Cuando corresponda, explicá cómo migrar datos previos, reproducir una falla parcial, reintentar o revertir.
3. Armá una matriz **Obligación | Cambio previsto | Prueba | Evidencia**. Indicá revisiones y fixtures que se fijarán. Planificá validar cada componente por separado y probar la integración con los SHAs candidatos cuando cambien. Basá los comandos en Compose, los scripts y la CI versionados.
4. Entregá un plan con objetivo, pasos ordenados, dependencias, riesgos y criterios de cierre. Para cambios pequeños, usá un plan breve. En una sesión de planificación, dejá el plan listo para revisión. En una sesión autorizada para implementar, presentá el plan antes de editar y continuá según el alcance pedido.
