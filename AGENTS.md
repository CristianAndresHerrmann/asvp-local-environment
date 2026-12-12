# Instrucciones de trabajo de ASVP

- Antes de editar, leé la tarea y sus fuentes, inspeccioná los repos afectados y presentá un plan proporcional al cambio. Si la sesión está en modo Plan o el pedido es de planificación, entregá el plan y esperá a que se habilite la ejecución. La elección del modelo no cambia este flujo.
- Usá [README.md](README.md) para la topología y el arranque, [ROADMAP.md](docs/product/ROADMAP.md) para el alcance de la tarea, [REQUIREMENTS.md](docs/product/REQUIREMENTS.md) para IDs y origen, y [DECISIONS.md](docs/architecture/DECISIONS.md) para restricciones aprobadas. Abrí solo las secciones y documentos del incremento pertinentes. Un borrador de diseño conserva su estado de propuesta hasta que se apruebe.
- Abrí la sesión en la raíz del entorno. La raíz versiona infraestructura, documentación e integración. `backend/` y `frontend/` tienen su propio Git. Leé las instrucciones de cada componente al entrar en él, revisá su estado con `git -C` y respetá cambios locales ajenos. Usá `manifest/components.json` para identificar los componentes fijados para integración.
- Respetá D-05 y la [política de CI](docs/architecture/CI_POLICY.md). Ejecutá los runtimes, las pruebas y las migraciones dentro de Docker con los comandos versionados. PowerShell orquesta el entorno desde el host. Usá fixtures propios, datos ficticios y los límites de confianza del incremento.
- Versioná el criterio y fijá las expectativas a partir de una fuente autorizada antes de ejecutar. Conservá el resultado por obligación, la procedencia y la evidencia original. Distinguí veredictos del producto, estado de ejecución y cobertura.
- Actualizá la documentación del repo raíz si el cambio altera alcance, contratos, decisiones o evidencia de cierre. Registrá en el informe la revisión comprobada, los checks ejecutados y las brechas reales.

Consultá el [catálogo de skills de ASVP](.agents/README.md) para aplicar el procedimiento correspondiente.
