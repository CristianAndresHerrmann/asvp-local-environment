# Skills de ASVP

Las skills definen cómo trabajan los asistentes de desarrollo en ASVP. El producto conserva sus pruebas ejecutables y sus veredictos determinísticos.

| Ruta en el repo raíz | Función |
| --- | --- |
| [`AGENTS.md`](../AGENTS.md) | Instrucciones permanentes, planificación previa, límites y fuentes del proyecto. |
| [`.agents/skills/`](skills/) | Fuente de los procedimientos. Cada carpeta tiene su propio `SKILL.md`; las referencias adicionales viven junto a la skill que las usa. |
| [`.claude/skills/`](../.claude/skills/) | Un adaptador por skill para el descubrimiento de Claude Code. Cada uno remite al procedimiento común. |
| [`CLAUDE.md`](../CLAUDE.md) | Importación de `AGENTS.md` para sesiones de Claude configuradas para leer `CLAUDE.md`. |
| [`.gemini/settings.json`](../.gemini/settings.json) | Agrega `AGENTS.md` como archivo de contexto de Gemini CLI y conserva el soporte de `GEMINI.md`. |

## Qué invocar

| Skill | Cuándo usarla | Qué entrega |
| --- | --- | --- |
| [`asvp-refine-requirements`](skills/asvp-refine-requirements/SKILL.md) | Un ticket tiene ambigüedades, contradicciones o criterios difíciles de comprobar. | Alcance y obligaciones trazables con fuentes, expectativas, evidencia y decisiones pendientes. |
| [`asvp-plan-change`](skills/asvp-plan-change/SKILL.md) | Hay que decidir cómo ejecutar una tarea o un incremento antes de editar. | Plan por repo, orden, dependencias, validación y criterio de cierre. |
| [`asvp-implement-change`](skills/asvp-implement-change/SKILL.md) | Ya están definidos el alcance y la aceptación de la tarea. | Cambios por repo con sus verificaciones y revisiones candidatas. |
| [`asvp-review-code`](skills/asvp-review-code/SKILL.md) | Se necesita una revisión del diff o una PR. | Hallazgos con ubicación, impacto y corrección sugerida. |
| [`asvp-verify-acceptance`](skills/asvp-verify-acceptance/SKILL.md) | Se necesita diseñar o ejecutar aceptación y regresión contra un criterio. | Evidencia reproducible y veredicto por obligación, cobertura y brechas. |

## Uso desde la raíz

Ejecutá el CLI desde el directorio que contiene `manifest/components.json`. Cada clon de componente tiene su propia raíz Git. Iniciar una sesión independiente dentro de un componente puede dejar las skills de la raíz fuera del descubrimiento.

| CLI | Descubrimiento e invocación | Fuente |
| --- | --- | --- |
| Antigravity CLI | Lee `.agents/skills/`. Usá `/skills` para verlas, `/skills reload` si agregaste archivos y `/asvp-plan-change` para invocar una skill. | [Agent skills](https://antigravity.google/docs/skills/#antigravity-cli) |
| Gemini CLI | Lee `.agents/skills/` en el workspace de confianza. Usá `/skills list` y pedí en el prompt que use la skill por nombre. | [Managing Agent Skills](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/using-agent-skills.md) · [Context files](https://geminicli.com/docs/cli/gemini-md/) |
| Codex CLI | Lee `.agents/skills/`. Usá `/skills` o mencioná `$asvp-plan-change` desde el prompt del CLI. | [Build skills](https://learn.chatgpt.com/docs/build-skills) |
| Claude Code | Lee los adaptadores en `.claude/skills/`. Usá `/asvp-plan-change` o el nombre de cualquiera de las otras skills. | [Skills](https://code.claude.com/docs/en/skills) · [Memory](https://code.claude.com/docs/en/memory) |

En Antigravity CLI, arrancá con `agy --mode=plan` para revisar el plan antes de habilitar la implementación. También podés elegir `Plan` en el panel `/config` para tu instalación. El modo de ejecución es independiente del modelo. [Execution modes](https://antigravity.google/docs/cli/modes/)

Ejemplo de sesión de planificación para I1-04.

```text
/asvp-plan-change Planificá I1-04 desde el roadmap. Mostrá el orden entre
backend, frontend y raíz, los criterios de salida y cómo recuperar la evidencia.
```

Después de revisar el plan, invocá `/asvp-implement-change` en una sesión habilitada para editar. Para el cierre, abrí otra sesión desde la raíz y pasale a `/asvp-verify-acceptance` el criterio autorizado, las revisiones y el escenario. Así puede definir sus assertions antes de leer el diff.

## Skills externas

ASVP ya usa Playwright Test para E2E. Una candidata para exploración interactiva es la skill oficial de Playwright CLI, que puede instalarse en el formato `.agents/skills/`. Incorporala si el trabajo pide explorar pantallas o diagnosticar interacciones repetidamente. Para revisar una falla de aceptación, conservá el oráculo y el primer resultado aunque uses un asistente de reparación de pruebas. [Playwright CLI](https://github.com/microsoft/playwright-cli) · [Playwright Test Agents](https://playwright.dev/docs/test-agents)

Al editar un procedimiento, actualizá el `SKILL.md` de `.agents/skills/`. Si cambia su nombre o descripción, actualizá también el adaptador correspondiente de Claude Code. Volvé a listar las skills desde la raíz después del cambio.
