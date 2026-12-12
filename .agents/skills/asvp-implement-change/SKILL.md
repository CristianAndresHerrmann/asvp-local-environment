---
name: asvp-implement-change
description: Implementa una tarea de ASVP con alcance y criterios definidos. Usá esta skill para programar funcionalidades, corregir bugs o refactorizar Laravel, React con Inertia o la integración Docker de ASVP.
---

# Implementar un cambio

1. Aplicá `AGENTS.md` y presentá o confirmá el plan antes de editar. Identificá repos, baseline, alcance confirmado y checks de salida. Si falta una definición material para una parte del cambio, registrá la dependencia y continuá con el trabajo independiente.
2. Seguí los puntos de entrada y convenciones existentes. Conservá la separación entre registro del criterio, ejecución, evaluación y almacenamiento de evidencia. Mantené la fuente del criterio, su versión y el commit evaluado unidos a la corrida. Conservá los contratos de Inertia, los datos previos y el historial de corridas donde corresponda.
3. Razoná sobre consistencia entre PostgreSQL, el worker y los artefactos cuando el cambio cruce esas fronteras. Cubrí fallos a mitad de una operación, retries y concurrencia cuando puedan alterar datos o duplicar efectos. Ajustá migraciones, interfaces, fixtures y pruebas solo en las rutas afectadas.
4. Ejecutá checks pertinentes en Docker. Usá Pest y los controles de backend, Vitest y los controles de frontend, y Playwright en la raíz según el cambio. Para integración de componentes, fijá revisiones candidatas completas según `docs/architecture/CI_POLICY.md`. Distinguí una corrida local con cambios sin commit de la CI sobre SHAs fijados.
5. Revisá el diff de cada repo y actualizá las referencias de documentación que cambian. Para el cierre de aceptación, pasá el criterio, los SHAs y el comando reproducible a `asvp-verify-acceptance`.

Entregá cambios por repo, criterios atendidos, comandos ejecutados con su resultado y limitaciones de la comprobación.
