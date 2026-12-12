---
name: asvp-verify-acceptance
description: Diseña y ejecuta QA de aceptación y regresión para ASVP. Usá esta skill para validar un ticket, un incremento o una revisión mediante API, E2E, assertions determinísticas y evidencia por obligación.
---

# Verificar aceptación

1. Leé `AGENTS.md`. Fijá la fuente, revisión e IDs de las obligaciones antes de examinar el diff. Registrá el SHA del software evaluado, las revisiones de ASVP que correspondan, el estado inicial y la versión del fixture y de los datos. Si una revisión no está fijada o el árbol tiene cambios locales, dejalo explícito.
2. Diseñá una prueba por comportamiento observable y vinculala con sus obligaciones. Elegí el nivel más directo que compruebe la regla. Para integración de persistencia o worker, ejercitá esa frontera. Para un recorrido real del revisor, usá Playwright en la raíz. Comprobá respuesta y estado posterior del mismo recurso cuando ambos sean relevantes.
3. En modo de diseño entregá casos, expectativas y cobertura prevista. Marcá los veredictos como pendientes. En modo de validación ejecutá los casos en Docker con los comandos del repositorio. Podés agregar pruebas de aceptación si la tarea lo pide. Durante la validación conservá intactas las expectativas y el código de producto. Documentá por separado cualquier propuesta de corregir el criterio, el test o el código.
4. Emití resultado por obligación. **Aprobado** si la evidencia decisiva coincide con la expectativa. **Fallido** si la contradice. **Bloqueado** si una precondición impide ejecutar el control. **Inconcluso** si la ejecución carece de una observación decisiva. **No cubierto** si ninguna prueba ejecutada evaluó la obligación y no hay un bloqueo registrado. Una evidencia de otro SHA se conserva como incompatible y aporta cero cobertura a la revisión evaluada.
5. Registrá el comando, entorno, revisiones, esperado, observado, motivo, ID de corrida y enlace o ruta de evidencia. Conservá el primer resultado y cualquier reintento por separado. Distinguí pruebas de la plataforma de pruebas que corresponden al software evaluado.

Entregá la matriz **Obligación | Caso | Esperado | Observado | Veredicto | Evidencia**, más cobertura y brechas. Para una matriz ilustrativa y el contenido mínimo de los artefactos, leé [Evidencia de aceptación](references/evidence.md).
