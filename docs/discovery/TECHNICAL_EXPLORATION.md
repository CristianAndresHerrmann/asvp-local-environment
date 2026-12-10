<a id="a4--plataforma-web-y-entradas-de-verificación"></a>

# A4 · Plataforma web y entradas de verificación

En este documento

[Qué entrega el usuario](#qué-entrega-el-usuario)[Cómo se conserva la cobertura al cambiar la entrada](#cómo-se-conserva-la-cobertura-al-cambiar-la-entrada)[Arquitectura inicial propuesta](#arquitectura-inicial-propuesta)[Límites, datos y fallos](#límites-datos-y-fallos)[Confianza y aislamiento](#confianza-y-aislamiento)[Organización Git y CI entre componentes](#organización-git-y-ci-entre-componentes)

**Dirección de producto confirmada el 08/12/2026.** La interfaz principal es una plataforma web que se adapta a cómo cada proyecto define funcionalidades y entrega software. El MVP corre localmente y prioriza costo monetario incremental cercano a cero. La tecnología de implementación y los conectores específicos permanecen abiertos.

<a id="qué-entrega-el-usuario"></a>

## Qué entrega el usuario

La unidad de trabajo propuesta es **una verificación de una funcionalidad o cambio**. Registrar por separado el comportamiento esperado, la versión que se va a verificar y las evidencias disponibles. El equipo elige sus fuentes habituales.

<div class="table-wrap" tabindex="0">

| Forma de trabajo         | Entrada práctica                                                                                   | Qué puede concluir la plataforma                                                                                                                                                       |
|--------------------------|----------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Ticket con PR            | Ticket o historia con criterios + PR vinculada + revisión exacta del repo.                         | El ticket aporta la expectativa. La PR identifica el cambio y las revisiones base y candidata. Los resultados corresponden al commit realmente probado.                                |
| Documentación en el repo | Documento de requisitos o escenarios acordados + checkout o snapshot identificable.                | Verificar contra la versión de esa especificación. El código es el objeto de prueba.                                                                                                   |
| Sin gestor de tickets    | Criterios escritos en la web + revisión local o artefacto identificable + instrucciones de prueba. | Mismo informe y trazabilidad. El equipo puede empezar sin integrar un proveedor.                                                                                                       |
| Solo repo o PR           | Versión del código, diff, suites o informes disponibles.                                           | Ejecutar controles técnicos y defensivos aplicables. Si la descripción de la PR contiene criterios autorizados, registrarlos; si faltan, declarar pendiente el cumplimiento funcional. |
| Solo ticket              | Criterios y ejemplos, sin una implementación identificada.                                         | Preparar el plan y señalar ambigüedades. La ejecución queda bloqueada hasta aportar una revisión o entorno verificable.                                                                |

</div>

**Flujo propuesto para la primera versión.** Crear proyecto → cargar una funcionalidad y sus criterios → identificar el commit y fixture local confiable → seleccionar checks aplicables → ejecutar o importar evidencia de esa revisión → revisar el informe web. Admitir inicialmente texto, referencias y archivos. Una URL de Jira o GitHub por sí sola no acredita que se haya importado su contenido. Integrar un proveedor de solo lectura cuando la carga manual se vuelva una fricción comprobada. Un ticket puede abarcar varias PR y una PR puede cubrir varios criterios; el informe conserva esos vínculos.

<a id="cómo-se-conserva-la-cobertura-al-cambiar-la-entrada"></a>

## Cómo se conserva la cobertura al cambiar la entrada

Cada proyecto define dónde viven sus criterios, cómo identifica la revisión y qué controles funcionales, técnicos y de seguridad corresponden. Una verificación guarda copias o referencias versionadas de esas entradas y muestra la cobertura de cada dimensión. Cambiar de Jira a un documento, o de una PR a un commit, cambia la procedencia y la carga de datos. Si la regla, el commit, el entorno y el perfil de controles son equivalentes, deben obtenerse los mismos resultados semánticos.

Por ejemplo, la regla «solo un supervisor puede cancelar una reserva» puede venir de un ticket, una especificación versionada o una carga manual aceptada. En cualquiera de esos flujos se puede observar el permiso por rol, el efecto sobre las plazas, la suite técnica y el resultado del análisis de dependencias de la revisión. Si falta una fuente autorizada para la regla, el cumplimiento queda pendiente; si falta el informe de dependencias, se muestra esa brecha en seguridad. Los datos que sí estén disponibles conservan su valor.

<a id="arquitectura-inicial-propuesta"></a>

## Arquitectura inicial propuesta

Interfaz web para proyecto, cambio e informe; aplicación de control para versionar entradas, coordinar corridas y registrar resultados; ejecutor local separado con operaciones autorizadas para fixtures propios. Los adaptadores normalizan resultados de suites y análisis defensivos. Cada fuente conserva procedencia, fecha y revisión. El veredicto proviene de criterios y observaciones reproducibles. Un hallazgo mantiene su estado de revisión y nunca se convierte automáticamente en incumplimiento funcional.

La opción de menor costo a probar es una aplicación web local, un proceso de ejecución y archivos o SQLite, usando herramientas gratuitas donde sus condiciones lo permitan. La CLI puede servir de adaptador para CI. En I1 se miden tiempo de autoría, duración y almacenamiento además del gasto facturado. El proyecto puede funcionar sin nube, proveedor de tickets, suscripción ni servicio de IA. Reconsiderar una integración auxiliar de IA únicamente si tiene una utilidad concreta, implementación sencilla y costo incremental comprobado de cero; queda fuera del roadmap vigente y de la evaluación de los resultados.

<a id="límites-datos-y-fallos"></a>

## Límites, datos y fallos

El plano de control mantiene criterio versionado, procedencia de cada expectativa, plan y política de ejecución. El ejecutor recibe solo el escenario autorizado y devuelve observaciones. El evaluador compara esas observaciones con las expectativas congeladas. Una pérdida de evidencia conserva los checks que ya terminaron. La reparación propone cambios revisables y crea una nueva corrida. La comparación entre intentos conserva la expectativa original.

![Flujo de verificación](../architecture/arquitectura.svg)

Modelo conceptual mínimo: un criterio tiene revisiones y obligaciones. Un escenario cubre una o más obligaciones y declara sus precondiciones. Una corrida apunta a revisiones específicas del criterio, prueba, fixture y aplicación. El resultado de cada obligación referencia observaciones y motivo del veredicto. Los artefactos grandes se guardan por referencia y huella. Un cambio en el contrato de observación invalida comparaciones hasta revisar su compatibilidad.

<div class="table-wrap" tabindex="0">

| Decisión abierta     | Candidatos y criterio de elección                                                                                                                                                                                                                                                                                            |
|----------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Lenguaje y runner    | Python + pytest facilita fixtures, parametrización y cercanía al piloto. La biblioteca estándar bastó para E1/E2. TypeScript + Playwright Test facilita crecer a UI y aprovechar su runner. Comparar expresividad del mismo escenario, instalación limpia y exportación. El lenguaje del spike es una decisión experimental. |
| Persistencia         | JSON y directorios por corrida para revisión con Git y CI. SQLite cuando se necesite buscar historial por criterio o comparar lotes. PostgreSQL cobra sentido con múltiples escritores o servicio persistente. Para el MVP propuesto alcanza escritura local por corrida con ID único y publicación al finalizar.            |
| Comunicación         | La web invoca la capa de control y consulta la corrida. El runner usa HTTP o archivos según el objeto evaluado. Agregar una cola persistente cuando concurrencia o cancelación lo justifiquen. Un job debe poder conservar intentos por separado si se reintenta.                                                            |
| Construir/reutilizar | Construir vínculo criterio–obligación–evidencia, clasificación, evaluación del verificador y exportación. Reutilizar clientes HTTP, runner de navegador, validadores de esquema y mecanismos de aislamiento. Adaptar un reporter antes de construir dashboard.                                                               |
| Operación            | Runtime local, artefactos saneados y manifiesto de revisiones. Inicialmente bastan duración por caso, estado, motivo y tamaño por corrida. Una traza distribuida cobra valor si hay workers remotos. No se requiere despliegue público para validar el flujo.                                                                |

</div>

<a id="confianza-y-aislamiento"></a>

## Confianza y aislamiento

Para la alternativa A se propone un runner propio con acciones cerradas sobre fixtures propios, loopback y datos ficticios. El piloto ejecuta procesos Python confiables con permisos ordinarios y **no ensaya aislamiento de código ajeno**. Antes de aceptar inputs externos, el intérprete tendría que validar operaciones y destinos, separar credenciales del control, limitar red/tiempo/recursos y sanear artefactos. Un ticket o una respuesta HTTP son datos, incluso si contienen órdenes para un agente. Con IA, el planificador carecería de acceso directo a ejecución y secretos.

<div class="table-wrap" tabindex="0">

| Modelo                       | Costo operativo y límite                                                                                                                                                    | Evaluación previa                                                                                                                                                                                                                                                                                                                                  |
|------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Procesos locales confiables  | Configuración baja, mismo host y permisos del usuario. Adecuado al fixture del piloto.                                                                                      | Comparar interferencias entre corridas y controlar limpieza.                                                                                                                                                                                                                                                                                       |
| Contenedor con restricciones | Empaqueta dependencias y facilita fijar versiones. Comparte elementos del kernel del host.                                                                                  | Para cargas externas evaluar capa adicional, red, volúmenes y permisos. Una imagen por sí sola no establece aislamiento suficiente.                                                                                                                                                                                                                |
| gVisor o microVM             | gVisor interpone un kernel de aplicación; Firecracker usa microVM y requiere infraestructura de virtualización adecuada. Más preparación y restricciones de compatibilidad. | E3 con cargas benignas solo si se amplía la confianza admitida. Medir arranque, compatibilidad y controles concretos antes de afirmar suficiencia. [gVisor](https://github.com/gvisor/gvisor/blob/master/g3doc/architecture_guide/intro_to_gvisor.md) · [Firecracker](https://github.com/firecracker-microvm/firecracker/blob/main/docs/design.md) |

</div>

<a id="organización-git-y-ci-entre-componentes"></a>

## Organización Git y CI entre componentes

<div class="table-wrap" tabindex="0">

| Organización                                         | Reproducción y cambio transversal                                                                                                       | Costo para un autor                                                                                                                                                           |
|------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Raíz única durante discovery y primer incremento web | Un checkout fija docs, ejemplos, protocolo y CI. Un cambio en formato y consumidor se revisa junto.                                     | Bajo. Extraer por ciclo de publicación o dependencias cuando exista motivo.                                                                                                   |
| Raíz + clones independientes ignorados               | La raíz mantiene manifiesto de URL y commit por componente. Un bootstrap clona los faltantes y comprueba el SHA de los presentes.       | Permite ciclos propios. Exige actualizar manifiesto y coordinar CI cuando cambia un contrato.                                                                                 |
| Submodules                                           | El superproyecto fija un commit por componente. Clonar con inicialización recursiva; la actualización del puntero se revisa en la raíz. | Referencias explícitas y soporte nativo. Más fricción al trabajar con commits no publicados o checkouts parciales. [Git](https://git-scm.com/book/en/v2/Git-Tools-Submodules) |

</div>

**Recomendación provisional.** Mantener código experimental y documentación en la raíz durante el primer incremento. Si aparece un runner que se publica por separado, la disposición local sugerida por el responsable sigue siendo viable. Antes de clonar, agregar rutas ancladas como `/backend/` o `/frontend/` al .gitignore de la raíz solo para componentes reales. Validar que Git las ignora y que el índice de la raíz no las rastrea. Cada componente conserva su suite y README. La raíz fija SHAs, contratos de integración y escenarios cruzados. Un PR del componente publica una revisión candidata; CI transversal combina esa revisión con las fijadas, corre el caso de compatibilidad y propone actualizar el manifiesto si pasa. Evitar sincronización automática que sobrescriba cambios locales. Ningún repo remoto ni entorno de despliegue fue creado en discovery.
