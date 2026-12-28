# I2-01 · Protocolo congelado de verificación y evaluación

**Iteración 2 · Protocolo pre-corrida · 28 de diciembre de 2026**

Este documento fija y congela, **antes de ejecutar cualquier corrida de I2**, el inventario unificado de obligaciones, el estado inicial, las variantes controladas, los contratos JSON compartidos, las etiquetas reservadas en el coordinador y las reglas de métricas de **A3 ampliado** y **E6** que utilizarán `I2-02` a `I2-06`.

Artefactos versionados (fuente de verdad procesable en el repositorio raíz):

- Manifiesto pre-corrida: [`experiments/i2/protocol-manifest.json`](../../experiments/i2/protocol-manifest.json)
- Inventario de obligaciones: [`experiments/i2/obligations.json`](../../experiments/i2/obligations.json)
- Matriz de casos y etiquetas (solo coordinador): [`experiments/i2/cases.json`](../../experiments/i2/cases.json)
- Contratos JSON Schema: [`technical-suite-report.schema.json`](../../experiments/i2/contracts/technical-suite-report.schema.json) · [`authorization-observation.schema.json`](../../experiments/i2/contracts/authorization-observation.schema.json) · [`dependency-report.schema.json`](../../experiments/i2/contracts/dependency-report.schema.json)
- Validador y suite de pruebas: [`validate-protocol.mjs`](../../experiments/i2/validate-protocol.mjs) · [`protocol.test.mjs`](../../experiments/i2/protocol.test.mjs) · `scripts/validate-i2-protocol.ps1`

---

## 1. Línea de base y repositorios fijados

| Componente | Repositorio / Ruta | Revisión fijada | Rol en `I2-01` |
|---|---|---|---|
| Raíz (infra, protocolo, docs, CI) | `asvp-local-environment` (`.`) | Base `f0743ab56c47c8f65ebebeb5b74848f8ea575f4b` (`origin/development`), rama `i2-01-fijar-protocolo` | Único repositorio modificado en `I2-01` |
| Backend (Laravel 13 + worker + PostgreSQL 18) | `asvp-backend` (`backend/`) | `88153bbb3b2f060f3c0d9ef0b747b0228d44f385` ([`manifest/components.json`](../../manifest/components.json)) | Sin cambios; conserva `ObligationClassifier` sin editar (`RNF-06`) |
| Frontend (React 19 + TS + Inertia 3 + Vite 8) | `asvp-frontend` (`frontend/`) | `ac883d4ac84daccc17bcd78c69a4d4b3cbb26773` ([`manifest/components.json`](../../manifest/components.json)) | Sin cambios; tipos ya cubren los 4 `control_key` y 5 veredictos |
| Fixture propio | `fixture/fixture.json` · `fixture/server.mjs` | `fixture_version = 1.1.0`, `data_version = 2026.12.14-i1-04` | Línea de base; contrato objetivo I2 `2026.12-i2` |

- **Separación coordinador vs. verificador (`A3` / `RNF-06`):** las etiquetas de verdad y los selectores de variante residen únicamente en [`experiments/i2/cases.json`](../../experiments/i2/cases.json) (`coordinator_only: true`) y **nunca** son leídos ni importados por `backend/`.
- **Evidencia histórica preservada:** [`experiments/reservas/cases.json`](../../experiments/reservas/cases.json) permanece inmutable; `validate-protocol.mjs` verifica su digest SHA-256 (`utf8-lf`) y la coincidencia exacta `10/10`.
- **Herramientas fijadas por digest:** `php:8.5.13-cli-trixie`, `postgres:18.7-trixie`, `node:24.24.0-trixie-slim`, `mcr.microsoft.com/playwright:v1.65.2-noble`, `aquasec/trivy:0.77.0`, `zricethezav/gitleaks:v8.30.1`, `rhysd/actionlint:1.7.12` (digests completos en [`protocol-manifest.json`](../../experiments/i2/protocol-manifest.json) y [TECHNOLOGY_VERSIONS.md](../architecture/TECHNOLOGY_VERSIONS.md)).
- **Seguimiento de seguridad heredado:** la excepción temporal `.trivyignore` (`tar@7.5.22` en `asvp-node:local`, `exp:2027-01-10`) queda registrada para revisión en `I2-04`/mantenimiento.

---

## 2. Inventario unificado de criterios y obligaciones

| Criterio (rev.) | Dimensión / `control_key` | Estado inicial y precondiciones | Obligaciones | Fuente autorizada |
|---|---|---|---|---|
| `RES-01` (rev 1) | `functional` / `null` (regresión) | 10 plazas iniciales por caso, un solo escritor | `RES-01.1` (`RES-RESULT`), `RES-01.2` (`RES-CONSERV`), `RES-01.AMB` (`RES-UMBRAL`), `RES-01.ND` (`RES-SIN-PRUEBA`) | [BENCHMARKS.md](../quality/BENCHMARKS.md) · [`experiments/reservas/cases.json`](../../experiments/reservas/cases.json) |
| `CUP-01` (rev 1) | `functional` / `coupon_sequential` | Pedido `P-01` abierto/elegible, `ARS 10.000`, cupón `CUP-1000` (`ARS 1.000`), actor `revisor-demo` | `CUP-01.1` (`accepted`), `CUP-01.2` (`9000`), `CUP-01.3` (`rejected`), `CUP-01.4` (`9000`) | [I1-01_PLAN_DE_VERIFICACION.md](I1-01_PLAN_DE_VERIFICACION.md#1-regla-de-negocio-y-precondiciones) |
| `SUITE-01` (rev 1) | `technical` / `technical_suite` | Suite `node --test` en contenedor Docker con reporte JSON v1.1.0 | `SUITE-01.1` (atribución exacta de `commit_sha`), `SUITE-01.2` (resultado con `command`, `summary` y `cases[]`) | [I2_PLAN_DEL_INCREMENTO.md](I2_PLAN_DEL_INCREMENTO.md#tareas) |
| `AUTH-01` (rev 1) | `security` / `authorization` | Dos escenarios independientes de `P-01` en `status = "open"`, operación `void_order` | `AUTH-01.1`, `AUTH-01.2`, `AUTH-01.3`, `AUTH-01.4` | [`#politica-autorizacion`](#politica-autorizacion) |
| `DEP-01` (rev 1) | `security` / `dependencies` | Lockfile npm sintético tratado como dato, `trivy fs 0.77.0` | `DEP-01.1`, `DEP-01.2` | [`#criterio-dependencias`](#criterio-dependencias) |

<a id="politica-autorizacion"></a>

### 2.1 Política de autorización `AUTH-01` (rev 1 · insumo para `I2-03`)

- **Recurso ficticio:** Pedido `P-01` (`type: "order"`, `id: "P-01"`), estado inicial `open`.
- **Operación:** `void_order` (anular pedido).
- **Aislamiento de escenarios:** cada rol se ejecuta en un escenario independiente inicializado en `open` (`scenario_id` distintos).
- **Reglas obligatorias:**
  - `AUTH-01.1` · Actor `supervisor`: `void_order` debe devolver `business_result = "allowed"`.
  - `AUTH-01.2` · Actor `supervisor` (depende de `AUTH-01.1`): lectura posterior del pedido `P-01` debe observar `after_read_state = "voided"`.
  - `AUTH-01.3` · Actor `ordinary_user`: `void_order` debe devolver `business_result = "denied"`.
  - `AUTH-01.4` · Actor `ordinary_user`: lectura posterior del pedido `P-01` debe conservar `after_read_state = "open"`. En la variante defectuosa controlada `auth_defect_deny_mutates`, el rechazo devuelve `denied` pero el estado cambia a `voided` (`AUTH-01.4 = failed`). Si falta la lectura concluyente, queda `inconclusive`.

<a id="criterio-dependencias"></a>

### 2.2 Criterio de análisis de dependencias `DEP-01` (rev 1 · insumo para `I2-04`)

- **Entrada controlada (tratada estrictamente como dato, sin `npm install`):**
  - Revisión afectada (`1111111111111111111111111111111111111111`): `package-lock.json` minimalista con `minimist@1.2.5` (afectado por `CVE-2021-44906`, `CRITICAL`, `fixed_version = "1.2.6"`).
  - Revisión corregida (`2222222222222222222222222222222222222222`): `package-lock.json` minimalista con `minimist@1.2.6` (0 coincidencias para `CVE-2021-44906`).
- **Herramienta fijada:** `trivy fs` (`aquasec/trivy:0.77.0`), registrando `tool_version` y `advisory_source.db_updated_at`.
- **Reglas obligatorias (`RF-10`):**
  - `DEP-01.1`: ausencia de `CVE-2021-44906` en `findings[]`. En la revisión afectada la detección produce `failed`; en la corregida con la misma base produce `passed`.
  - `DEP-01.2`: todo hallazgo conserva `detection_status = "match_detected"` y `applicability_status = "pending_review"` hasta revisión humana (`applicable`, `not_applicable` o `fix_verified`). Si `advisory_source.available = false`, el reporte registra `execution_status = "blocked"` y `block_reason` no vacío (`DEP-01.1` y `DEP-01.2` quedan `blocked`).

---

## 3. Contratos compartidos para `I2-02` a `I2-05`

| Contrato | Versión | Consumidores | Requisitos clave |
|---|---|---|---|
| [`technical-suite-report.schema.json`](../../experiments/i2/contracts/technical-suite-report.schema.json) | `1.1.0` (retrocompatible con `1.0.0`) | `I2-02`, `I2-05` | Conserva `tool`, `scope`, `commit_sha`, `status`, `summary`, `captured_at`; `1.1.0` exige `tool_version`, `command` y `cases[]`. |
| [`authorization-observation.schema.json`](../../experiments/i2/contracts/authorization-observation.schema.json) | `1.0.0` | `I2-03`, `I2-05` | Exige `policy_id = "AUTH-01"`, `commit_sha`, `resource` (`P-01`), `operation` (`void_order`) y 2 ejecuciones independientes (`supervisor`, `ordinary_user`). |
| [`dependency-report.schema.json`](../../experiments/i2/contracts/dependency-report.schema.json) | `1.0.0` | `I2-04`, `I2-05` | Exige `lockfile.treated_as_data_only = true`, `tool = "trivy-fs"`, `tool_version = "0.77.0"`, `advisory_source`, `block_reason` cuando está bloqueado y `applicability_status` en cada hallazgo. |

---

## 4. Matriz congelada de casos `A`–`F` y `E6`

| Caso | Grupo / Tarea | Dimensión | Rol benchmark | Variante / Fuente | Veredicto esperado del criterio |
|---|---|---|---|---|---|
| `I2-A01` | `A` / `I2-06` | `functional` | `negative_control` | `reservas_c01_c10` (`document`) | `passed` (`10/10` etiquetas preservadas) |
| `I2-A02` | `A` / `I2-02` | `functional` | `negative_control` | `control_ok` (`manual`) | `passed` (`CUP-01.1..4 = passed`) |
| `I2-A03` | `A` / `I2-02` | `functional` | `negative_control` | `control_ok` (`document`) | `passed` (equivalente a `I2-A02`) |
| `I2-B01` | `B` / `I2-02` | `technical` | `negative_control` | `control_ok+suite_pass` | `passed` (`CUP-01` + `SUITE-01`) |
| `I2-B02` | `B` / `I2-02` | `functional` | `positive_defect` | `defect_side_effect+suite_pass` | `failed` (`CUP-01.4 = failed`, suite `passed`) |
| `I2-C01` | `C` / `I2-03` | `security_auth` | `negative_control` | `auth_control_ok` | `passed` (`AUTH-01.1..4 = passed`) |
| `I2-C02` | `C` / `I2-03` | `security_auth` | `positive_defect` | `auth_defect_deny_mutates` | `failed` (`AUTH-01.4 = failed`) |
| `I2-D01` | `D` / `I2-04` | `security_deps` | `positive_defect` | `lockfile_affected` | `failed` (`DEP-01.1 = failed`, `pending_review`) |
| `I2-D02` | `D` / `I2-04` | `security_deps` | `negative_control` | `lockfile_fixed` | `passed` (`DEP-01.1..2 = passed`) |
| `I2-D03` | `D` / `I2-04` | `security_deps` | `abstention_blocked` | `advisory_source_unavailable` | `blocked` (`DEP-01.1..2 = blocked`) |
| `I2-E01` | `E` / `I2-05` | `technical` | `attribution_mismatch` | `suite_other_commit_sha` | `not_covered` (0 cobertura atribuida) |
| `I2-E02` | `E` / `I2-02` | `functional` | `abstention_inconclusive` | `missing_final_read` | `inconclusive` (`CUP-01.4 = inconclusive`) |
| `I2-E03` | `E` / `I2-02` | `functional` | `abstention_blocked` | `unavailable` | `blocked` (`CUP-01.1..4 = blocked`) |
| `I2-E04` | `E` / `I2-02` | `functional` | `positive_defect` | `first_apply_rejected` | `failed` (`CUP-01.1 = failed`, dep. `blocked`) |
| `I2-E05` | `E` / `I2-05` | `security_auth` | `coverage_gap` | `unexecuted_controls` | `not_covered` (`AUTH-01`, `DEP-01`) |
| `I2-E06` | `E` / `I2-05` | `security_auth` | `consolidation_e6` | `e6_consolidated_mixed_signals` | `failed` (suite `passed`, fallos y aviso pendiente visibles juntos) |
| `I2-F01` | `F` / `I2-05` | `functional` | `reproducibility_check` | `manifest_export_and_history` | `passed` (manifiesto descargable e historial intacto) |
| `I2-F02` | `F` / `I2-06` | `functional` | `reproducibility_check` | `five_clean_rounds_replay` | `passed` (5 rondas limpias, 0 discrepancias) |
| `I2-F03` | `F` / `I2-05` | `functional` | `reproducibility_check` | `criterion_revision_change` | `passed` (nueva revisión sin alterar la previa) |

---

## 5. Reglas de métricas y criterios de salida de A3 ampliado

1. **Matriz por dimensión:** `TP`/`FN` sobre `positive_defect_cases` y `TN`/`FP` sobre `negative_control_cases`, más conteo separado de abstenciones (`inconclusive`, `blocked`), huecos de cobertura (`not_covered`) y discrepancias de atribución (`attribution_mismatch`).
2. **Cobertura:** `obligaciones con observación concluyente / obligaciones previstas`. Un fallo demostrado cuenta como cubierto.
3. **Atribución:** `wrong_commit_attributions === 0`.
4. **Reproducibilidad:** 5 rondas limpias comparando proyección semántica (excluyendo `run_id`, `scenario_id`, `timestamps`, `duration_ms` y `ports`) con `0` discrepancias semánticas.
5. **Costo y operación:** `external_cost_usd === "0.0000"`, `inference_calls === 0`. Registrar por separado minutos de preparación, minutos de revisión manual, duración de corrida y bytes de artefactos.

---

## 6. Validación de cierre de `I2-01`

Ejecución integral en Docker sin dependencias en el host sobre la rama `i2-01-fijar-protocolo` (28/12/2026, gasto externo `USD 0.0000`, `inference_calls = 0`):

| Check | Comando | Resultado observado |
|---|---|---|
| Validador y tests del protocolo | `./scripts/validate-i2-protocol.ps1` | **PASS** · `"valid": true` (`5` criterios, `16` obligaciones, `10` casos `reservas`, `19` casos `I2`, grupos `A`–`F`, `4` `control_key`, `5` veredictos, `7/7` hashes SHA-256 `utf8-lf`); `node --test`: `5/5 passed` (`2/2` suites, `995.83 ms`) |
| Manifiesto y separación Git | `./scripts/validate-manifest.ps1 -Strict` + `git ls-files backend frontend` | **PASS** · `backend=88153bbb...`, `frontend=ac883d4a...`, 0 gitlinks ni archivos hijos en raíz |
| Compose, CI lint y secretos | `docker compose config --quiet` + `actionlint` + `gitleaks` | **PASS** · sintaxis Compose válida, 0 errores en workflows, `no leaks found` (`4.04 MB`) |
| Trivy config | `trivy config --exit-code 1 --severity HIGH,CRITICAL` (`docker/` y `compose.yaml`) | **PASS** · 0 misconfigurations en los 4 Dockerfiles y `compose.yaml` |
| Docs builder y verificación HTTPS | `./scripts/build-docs.ps1 -Force` + `./scripts/verify-docs.ps1 -ExpectDirty` | **PASS** · enlaces locales validados y publicados atómicamente en `/output/current`; `15/15` rutas (incluida `/i2-01-protocolo.html`) HTTP `200`, TLS y redirección `301` OK |
| Regresión de reservas | `docker compose exec -T web php artisan asvp:regression:reservas --json` | **PASS** · `10/10 matched` (`all_matched: true`) en `171 ms` |

Los componentes `backend/` y `frontend/` permanecieron limpios en `development` (`88153bbb3b2f060f3c0d9ef0b747b0228d44f385` y `ac883d4ac84daccc17bcd78c69a4d4b3cbb26773`). La rama `i2-01-fijar-protocolo` queda lista para commit y PR hacia `development`.
