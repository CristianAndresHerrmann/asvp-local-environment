<a id="autonomous-software-verification-platform--revisión-de-la-iteración-0"></a>

# Autonomous Software Verification Platform · Revisión de la Iteración 0

En este documento

[Qué debe verificar la plataforma](#qué-debe-verificar-la-plataforma)[Revisión por sección](#revisión-por-sección)[Qué sostiene la evidencia](#qué-sostiene-la-evidencia)[Verificación de las condiciones de salida](#verificación-de-las-condiciones-de-salida)[Acceso individual desde el chat](#acceso-individual-desde-el-chat)

**Actualizado el 8 de diciembre de 2026.** Iteración 0 revisada y aceptada como base evolutiva para arrancar. El próximo trabajo es diseñar y construir el primer recorrido web de I1. El benchmark ampliado y la validación del MVP siguen pendientes.

<a id="qué-debe-verificar-la-plataforma"></a>

## Qué debe verificar la plataforma

El producto será una plataforma web adaptada al flujo de cada proyecto. Se prioriza el costo cercano a cero y se excluyen servicios de IA del alcance actual. El objetivo es determinar si una entrega cumple los requerimientos, si está completa frente al alcance acordado y si ofrece la robustez, seguridad y demás atributos de calidad necesarios para su uso. El informe debe mostrar tanto lo comprobado como lo pendiente. La [visión de producto](docs/product/PRODUCT_VISION.md) desarrolla las tres perspectivas y un ejemplo de cancelación de reservas. Los [requerimientos RF-08 a RF-12](docs/product/REQUIREMENTS.md) traducen esta aclaración en capacidades preliminares.

**Cambio respecto del piloto.** E1/E2 midieron únicamente verificación funcional y reproducción. El [ensayo E6](docs/discovery/EXPERIMENTS.md) propone reunir resultados técnicos, funcionales y de seguridad en una misma revisión. Está diseñado y pendiente de ejecución. El ZIP corresponde a la entrega original del 07/12.

<a id="revisión-por-sección"></a>

## Revisión por sección

El Markdown puede usarse como registro de revisión. En la última columna se puede dejar «Conforme» o «Cambios» y una observación, sin alterar la evidencia original. Los enlaces relativos funcionan en el paquete completo extraído y respetan la estructura prevista para el repositorio raíz.

<div class="table-wrap" tabindex="0">

| Actividad                  | Documentación disponible                                                                                                                                                                                            | Pregunta para la revisión                                                                                      | Conformidad / cambios                                    |
|----------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------|----------------------------------------------------------|
| A0 · Plan                  | [Plan aprobado](docs/discovery/DISCOVERY_PLAN.md)                                                                                                                                                                   | Secuencia y criterios de cierre.                                                                               | Conforme, 07/12/2026                                     |
| A1 · Problema y dominio    | [Definición, casos y glosario](docs/discovery/PROBLEM_DEFINITION.md)                                                                                                                                                | ¿El veredicto por obligación representa la decisión que querés poder tomar?                                    | Conforme                                                 |
| A2 · Antecedentes          | [Estado del arte](docs/discovery/STATE_OF_THE_ART.md) · [Comparación de herramientas](docs/discovery/COMPETITIVE_ANALYSIS.md)                                                                                       | ¿Qué capacidades vale la pena reutilizar y qué diferenciación habría que demostrar?                            | Conforme                                                 |
| A3 · Evaluación            | [Protocolo y etiquetas](docs/quality/BENCHMARKS.md)                                                                                                                                                                 | ¿Los controles, defectos y abstenciones evalúan lo que importa?                                                | Conforme con el protocolo ampliado; ejecución pendiente  |
| A4 · Diseño                | [Alternativas técnicas y Git](docs/discovery/TECHNICAL_EXPLORATION.md) · [Learning path](docs/discovery/LEARNING_PATH.md)                                                                                           | ¿El límite de confianza, las responsabilidades y la organización propuesta sirven para un proyecto individual? | Conforme con el enfoque web adaptable a cada proyecto    |
| A5 · Experimentos          | [Resultados y reproducción](docs/discovery/EXPERIMENTS.md) · [Evidencia original](experiments/reservas/observado.json)                                                                                              | ¿Alcanza esta evidencia para avanzar al segundo dominio?                                                       | Conforme para el piloto; ampliar cobertura por dimensión |
| A6 · Producto y viabilidad | [Visión](docs/product/PRODUCT_VISION.md) · [Requerimientos](docs/product/REQUIREMENTS.md) · [Alternativas de MVP](docs/product/MVP_DEFINITION.md) · [Viabilidad y riesgos](docs/discovery/FEASIBILITY_AND_RISKS.md) | ¿Qué alternativa querés llevar a diseño detallado y con qué exclusiones?                                       | Conforme como base revisable                             |
| A7 · Consolidación         | [Decisiones y supuestos](docs/architecture/DECISIONS.md) · [Roadmap](docs/product/ROADMAP.md)                                                                                                                       | ¿Qué propuestas aprobás, cuáles modificarías y cuáles siguen abiertas?                                         | Conforme con el roadmap actual sin servicios de IA       |

</div>

<a id="qué-sostiene-la-evidencia"></a>

## Qué sostiene la evidencia

Se abordaron los entregables del plan y se ejecutaron E1 y E2 con un fixture propio. En cada una de cinco rondas, se detectaron los dos pares defectuosos, ningún control correcto fue señalado como defecto y coincidieron las diez clasificaciones previstas. Todas las rondas conservaron los mismos registros semánticos. El piloto usa criterios preestructurados y expectativas manuales. El tiempo de autoría, la detección automática de ambigüedad, la transferencia a dominios nuevos y la demanda comercial siguen sin medir.

<a id="verificación-de-las-condiciones-de-salida"></a>

## Verificación de las condiciones de salida

<div class="table-wrap" tabindex="0">

| Condición del plan                                                | Resultado técnico para revisión                                                                                                                                                                                                                                                              |
|-------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Dominio, actores, límites y caso integral                         | Cubierta documentalmente en A1, con separación de respuesta, efecto lateral y evidencia parcial.                                                                                                                                                                                             |
| Antecedentes y alternativas fundados                              | A2 compara literatura, runners y proveedores. A4 y A6 comparan tres enfoques. Las capacidades comerciales están respaldadas por documentación del proveedor; no se midieron en el laboratorio.                                                                                               |
| Experimentos indispensables                                       | E1 y E2 ejecutados y repetidos. Evaluación ampliada de A3 y E6 pendientes para el MVP web. E3 (aislamiento) y E5 (testing de UI) quedan condicionados al alcance; E4 (IA) está fuera de la hoja de ruta. Si cambia el alcance, reevaluar los ensayos indispensables antes de aceptar el MVP. |
| Viabilidad para una persona con recursos propios                  | Demostrada para el piloto local. MVP web pendiente de validación integral; incorporación de un segundo dominio y costo de autoría son las principales verificaciones de I1 e I2.                                                                                                             |
| Visión, requisitos, organización, aprendizaje y primer incremento | Disponibles en A4, A6 y A7; dirección del producto conforme y diseño de implementación pendiente.                                                                                                                                                                                            |
| Riesgos y seguimiento                                             | Riesgos, supuestos y criterios para retomar documentados. Conformidades por sección registradas. La incorporación al futuro repositorio raíz sigue pendiente.                                                                                                                                |

</div>

**Actualizado el 14 de diciembre de 2026.** Iteración 0 revisada y aceptada como base evolutiva. **I1-01** e **I1-02** están validadas en diseño. **I1-03** tiene el entorno Docker Compose y la validación técnica local informados, con smoke, persistencia tras recrear contenedores, Playwright E2E, backup y restauración. GitHub Actions registró ejecuciones exitosas de las CI principales de [raíz](https://github.com/CristianAndresHerrmann/asvp-local-environment/actions/runs/48528709769), [backend](https://github.com/CristianAndresHerrmann/asvp-backend/actions/runs/48528552430) y [frontend](https://github.com/CristianAndresHerrmann/asvp-frontend/actions/runs/48527703243). **I1-04** quedó implementado y validado localmente en Docker sobre las ramas `feat/i1-04-web-verification` ([I1-04_INFORME.md](docs/iterations/I1-04_INFORME.md)), pendiente de PR/merge a `development`, fijación de SHAs en `manifest/components.json` y revisión final en [I1-05](docs/product/ROADMAP.md#i1-05).

**Actualizado el 16 de diciembre de 2026.** **I1-04** fue integrado en `development` y fijado en [manifest/components.json](manifest/components.json) (`backend=88153bbb...`, `frontend=ac883d4a...`). **I1-05** completó la auditoría sobre los SHAs integrados y cerró Iteración 1 en [I1-05_INFORME.md](docs/iterations/I1-05_INFORME.md) (`USD 0.0000`, regresión `10/10`, integridad SHA-256 verificada tras recrear contenedores, brechas e incidencias registradas), dejando lista la línea de base para iniciar **I2-01** (priorizando **E6** y **A3 ampliado**).

**Actualizado el 28 de diciembre de 2026.** **I1-05** quedó integrado en `development` del repo raíz (`f0743ab`). **I2-01** quedó completada en la rama de tarea `i2-01-fijar-protocolo` con el protocolo congelado en [I2-01_PROTOCOLO.md](docs/iterations/I2-01_PROTOCOLO.md), el manifiesto pre-corrida ([`experiments/i2/protocol-manifest.json`](experiments/i2/protocol-manifest.json)), el inventario de obligaciones, la matriz de casos reservada en el coordinador, los 3 contratos JSON Schema y el validador ejecutable en Docker (`./scripts/validate-i2-protocol.ps1`), pendiente únicamente de PR/merge a `development`. **I2-02** a **I2-06** permanecen pendientes de ejecución.

El [plan de I2](docs/iterations/I2_PLAN_DEL_INCREMENTO.md) define cómo evaluar una misma revisión con pruebas funcionales y técnicas, controles de autorización y hallazgos de dependencias. E6 y la evaluación ampliada de A3 siguen pendientes de ejecución.

- **Informes de Iteración 1:** [I1-03_INFORME.md](docs/iterations/I1-03_INFORME.md) · [I1-04_INFORME.md](docs/iterations/I1-04_INFORME.md) · [I1-05_INFORME.md](docs/iterations/I1-05_INFORME.md) · [TECHNOLOGY_VERSIONS.md](docs/architecture/TECHNOLOGY_VERSIONS.md) · [CI_POLICY.md](docs/architecture/CI_POLICY.md)
- **Protocolo de Iteración 2:** [I2-01_PROTOCOLO.md](docs/iterations/I2-01_PROTOCOLO.md) · [I2_PLAN_DEL_INCREMENTO.md](docs/iterations/I2_PLAN_DEL_INCREMENTO.md)

<a id="acceso-individual-desde-el-chat"></a>

## Acceso individual desde el chat

- **A0 y A1** · [DISCOVERY_PLAN.md](docs/discovery/DISCOVERY_PLAN.md) · [PROBLEM_DEFINITION.md](docs/discovery/PROBLEM_DEFINITION.md)
- **A2** · [STATE_OF_THE_ART.md](docs/discovery/STATE_OF_THE_ART.md) · [COMPETITIVE_ANALYSIS.md](docs/discovery/COMPETITIVE_ANALYSIS.md)
- **A3 y A4** · [BENCHMARKS.md](docs/quality/BENCHMARKS.md) · [TECHNICAL_EXPLORATION.md](docs/discovery/TECHNICAL_EXPLORATION.md) · [LEARNING_PATH.md](docs/discovery/LEARNING_PATH.md)
- **A5** · [EXPERIMENTS.md](docs/discovery/EXPERIMENTS.md)
- **A6** · [PRODUCT_VISION.md](docs/product/PRODUCT_VISION.md) · [REQUIREMENTS.md](docs/product/REQUIREMENTS.md) · [MVP_DEFINITION.md](docs/product/MVP_DEFINITION.md) · [FEASIBILITY_AND_RISKS.md](docs/discovery/FEASIBILITY_AND_RISKS.md)
- **A7** · [DECISIONS.md](docs/architecture/DECISIONS.md) · [ROADMAP.md](docs/product/ROADMAP.md)
