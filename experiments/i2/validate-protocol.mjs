import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const SHA1_REGEX = /^[0-9a-f]{40}$/;
const SHA256_REGEX = /^[0-9a-f]{64}$/;
const FLOATING_REFS = new Set(['main', 'master', 'development', 'develop', 'dev', 'head', 'latest']);
const VALID_VERDICTS = new Set(['passed', 'failed', 'inconclusive', 'blocked', 'not_covered']);
const VALID_COVERAGE = new Set(['covered', 'not_covered', 'blocked']);
const VALID_CONTROL_KEYS = new Set(['coupon_sequential', 'technical_suite', 'authorization', 'dependencies']);
const VALID_ACCEPTANCE_GROUPS = new Set(['A', 'B', 'C', 'D', 'E', 'F']);
const VALID_BENCHMARK_ROLES = new Set([
  'positive_defect',
  'negative_control',
  'abstention_inconclusive',
  'abstention_blocked',
  'coverage_gap',
  'attribution_mismatch',
  'consolidation_e6',
  'reproducibility_check',
]);

const EXPECTED_INPUT_PATHS = [
  'experiments/reservas/cases.json',
  'experiments/i2/obligations.json',
  'experiments/i2/cases.json',
  'experiments/i2/contracts/technical-suite-report.schema.json',
  'experiments/i2/contracts/authorization-observation.schema.json',
  'experiments/i2/contracts/dependency-report.schema.json',
  'manifest/components.json',
];

function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function isIsoDateTime(value) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/.test(value)) {
    return false;
  }
  return !Number.isNaN(Date.parse(value));
}

function isPinnedSha(value) {
  return typeof value === 'string' && !FLOATING_REFS.has(value.toLowerCase()) && SHA1_REGEX.test(value);
}

export function sha256Utf8Lf(filePath) {
  const normalized = fs.readFileSync(filePath, 'utf8').replace(/\r\n/g, '\n');
  return crypto.createHash('sha256').update(normalized, 'utf8').digest('hex');
}

function readJson(filePath, errors) {
  if (!fs.existsSync(filePath)) {
    errors.push(`Archivo faltante: ${filePath}`);
    return null;
  }
  try {
    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
  } catch (err) {
    errors.push(`JSON inválido en ${filePath}: ${err.message}`);
    return null;
  }
}

function stripFragment(ref) {
  const idx = ref.indexOf('#');
  return idx === -1 ? ref : ref.slice(0, idx);
}

export function validateContractPayload(contractName, payload) {
  const errors = [];
  if (!isPlainObject(payload)) {
    return { valid: false, errors: [`${contractName}: el payload debe ser un objeto JSON.`] };
  }

  if (contractName === 'technical-suite-report') {
    if (payload.schema_version !== '1.0.0' && payload.schema_version !== '1.1.0') {
      errors.push('schema_version debe ser "1.0.0" o "1.1.0".');
    }
    if (!isNonEmptyString(payload.tool)) errors.push('tool requerido.');
    if (!isNonEmptyString(payload.scope)) errors.push('scope requerido.');
    if (!isPinnedSha(payload.commit_sha)) errors.push('commit_sha debe ser SHA hex de 40 caracteres.');
    if (payload.status !== 'passed' && payload.status !== 'failed') {
      errors.push('status debe ser "passed" o "failed".');
    }
    if (!isIsoDateTime(payload.captured_at)) errors.push('captured_at debe ser ISO-8601 válido.');
    if (!isPlainObject(payload.summary)) {
      errors.push('summary debe ser un objeto.');
    } else {
      for (const field of ['total', 'passed', 'failed']) {
        if (!Number.isInteger(payload.summary[field]) || payload.summary[field] < 0) {
          errors.push(`summary.${field} debe ser entero >= 0.`);
        }
      }
      if ('skipped' in payload.summary && (!Number.isInteger(payload.summary.skipped) || payload.summary.skipped < 0)) {
        errors.push('summary.skipped debe ser entero >= 0.');
      }
    }

    if (payload.schema_version === '1.1.0') {
      if (!isNonEmptyString(payload.tool_version)) errors.push('tool_version requerido en 1.1.0.');
      if (!isNonEmptyString(payload.command)) errors.push('command requerido en 1.1.0.');
      if (!Array.isArray(payload.cases)) {
        errors.push('cases debe ser un array en 1.1.0.');
      } else {
        for (const [idx, item] of payload.cases.entries()) {
          if (!isPlainObject(item)) {
            errors.push(`cases[${idx}] debe ser objeto.`);
            continue;
          }
          if (!isNonEmptyString(item.id)) errors.push(`cases[${idx}].id requerido.`);
          if (!isNonEmptyString(item.name)) errors.push(`cases[${idx}].name requerido.`);
          if (!['passed', 'failed', 'skipped'].includes(item.status)) {
            errors.push(`cases[${idx}].status inválido.`);
          }
          const allowedCaseKeys = new Set(['id', 'name', 'status', 'duration_ms', 'message']);
          for (const key of Object.keys(item)) {
            if (!allowedCaseKeys.has(key)) {
              errors.push(`cases[${idx}] contiene propiedad no permitida: ${key}.`);
            }
          }
        }
      }
    }
    return { valid: errors.length === 0, errors };
  }

  if (contractName === 'authorization-observation') {
    const allowedTop = new Set([
      'schema_version',
      'policy_id',
      'policy_revision',
      'commit_sha',
      'resource',
      'operation',
      'role_executions',
      'captured_at',
    ]);
    for (const key of Object.keys(payload)) {
      if (!allowedTop.has(key)) errors.push(`Propiedad no permitida: ${key}.`);
    }
    if (payload.schema_version !== '1.0.0') errors.push('schema_version debe ser "1.0.0".');
    if (payload.policy_id !== 'AUTH-01') errors.push('policy_id debe ser "AUTH-01".');
    if (!(isNonEmptyString(payload.policy_revision) || Number.isInteger(payload.policy_revision))) {
      errors.push('policy_revision requerido.');
    }
    if (!isPinnedSha(payload.commit_sha)) errors.push('commit_sha inválido.');
    if (!isPlainObject(payload.resource)
      || payload.resource.type !== 'order'
      || payload.resource.id !== 'P-01'
      || payload.resource.initial_state !== 'open') {
      errors.push('resource debe ser { type: "order", id: "P-01", initial_state: "open" }.');
    }
    if (payload.operation !== 'void_order') errors.push('operation debe ser "void_order".');
    if (!isIsoDateTime(payload.captured_at)) errors.push('captured_at debe ser ISO-8601 válido.');
    if (!Array.isArray(payload.role_executions) || payload.role_executions.length !== 2) {
      errors.push('role_executions debe contener exactamente 2 ejecuciones independientes.');
    } else {
      const rolesSeen = new Set();
      const scenarioIds = new Set();
      const allowedExecKeys = new Set([
        'scenario_id',
        'role',
        'initial_read_state',
        'business_result',
        'after_read_state',
        'read_incomplete',
        'evidence_codes',
      ]);
      for (const [idx, exec] of payload.role_executions.entries()) {
        if (!isPlainObject(exec)) {
          errors.push(`role_executions[${idx}] debe ser objeto.`);
          continue;
        }
        for (const key of Object.keys(exec)) {
          if (!allowedExecKeys.has(key)) errors.push(`role_executions[${idx}] propiedad no permitida: ${key}.`);
        }
        if (!isNonEmptyString(exec.scenario_id)) errors.push(`role_executions[${idx}].scenario_id requerido.`);
        if (scenarioIds.has(exec.scenario_id)) errors.push('Los escenarios de cada rol deben ser independientes (scenario_id distinto).');
        scenarioIds.add(exec.scenario_id);
        if (exec.role !== 'supervisor' && exec.role !== 'ordinary_user') {
          errors.push(`role_executions[${idx}].role inválido.`);
        }
        rolesSeen.add(exec.role);
        if (!(exec.initial_read_state === null || typeof exec.initial_read_state === 'string')) {
          errors.push(`role_executions[${idx}].initial_read_state inválido.`);
        }
        if (!['allowed', 'denied', null].includes(exec.business_result)) {
          errors.push(`role_executions[${idx}].business_result inválido.`);
        }
        if (!(exec.after_read_state === null || typeof exec.after_read_state === 'string')) {
          errors.push(`role_executions[${idx}].after_read_state inválido.`);
        }
        if (typeof exec.read_incomplete !== 'boolean') {
          errors.push(`role_executions[${idx}].read_incomplete debe ser booleano.`);
        }
        if (!Array.isArray(exec.evidence_codes) || exec.evidence_codes.length === 0 || !exec.evidence_codes.every(isNonEmptyString)) {
          errors.push(`role_executions[${idx}].evidence_codes debe contener al menos un código.`);
        }
      }
      if (!rolesSeen.has('supervisor') || !rolesSeen.has('ordinary_user')) {
        errors.push('role_executions debe incluir tanto supervisor como ordinary_user.');
      }
    }
    return { valid: errors.length === 0, errors };
  }

  if (contractName === 'dependency-report') {
    const allowedTop = new Set([
      'schema_version',
      'commit_sha',
      'lockfile',
      'tool',
      'tool_version',
      'advisory_source',
      'execution_status',
      'block_reason',
      'findings',
      'captured_at',
    ]);
    for (const key of Object.keys(payload)) {
      if (!allowedTop.has(key)) errors.push(`Propiedad no permitida: ${key}.`);
    }
    if (payload.schema_version !== '1.0.0') errors.push('schema_version debe ser "1.0.0".');
    if (!isPinnedSha(payload.commit_sha)) errors.push('commit_sha inválido.');
    if (!isPlainObject(payload.lockfile)) {
      errors.push('lockfile debe ser objeto.');
    } else {
      if (!isNonEmptyString(payload.lockfile.path)) errors.push('lockfile.path requerido.');
      if (payload.lockfile.ecosystem !== 'npm') errors.push('lockfile.ecosystem debe ser "npm".');
      if (typeof payload.lockfile.sha256 !== 'string' || !SHA256_REGEX.test(payload.lockfile.sha256)) {
        errors.push('lockfile.sha256 debe ser hex de 64 caracteres.');
      }
      if (payload.lockfile.treated_as_data_only !== true) {
        errors.push('lockfile.treated_as_data_only debe ser true.');
      }
    }
    if (payload.tool !== 'trivy-fs') errors.push('tool debe ser "trivy-fs".');
    if (payload.tool_version !== '0.77.0') errors.push('tool_version debe ser "0.77.0".');
    if (!isPlainObject(payload.advisory_source)) {
      errors.push('advisory_source debe ser objeto.');
    } else {
      if (!isNonEmptyString(payload.advisory_source.name)) errors.push('advisory_source.name requerido.');
      if (!(payload.advisory_source.db_updated_at === null || typeof payload.advisory_source.db_updated_at === 'string')) {
        errors.push('advisory_source.db_updated_at inválido.');
      }
      if (typeof payload.advisory_source.available !== 'boolean') {
        errors.push('advisory_source.available debe ser booleano.');
      }
    }
    if (payload.execution_status !== 'completed' && payload.execution_status !== 'blocked') {
      errors.push('execution_status debe ser "completed" o "blocked".');
    }
    if (payload.execution_status === 'blocked' && !isNonEmptyString(payload.block_reason)) {
      errors.push('block_reason es obligatorio cuando execution_status === "blocked".');
    }
    if (!isIsoDateTime(payload.captured_at)) errors.push('captured_at debe ser ISO-8601 válido.');
    if (!Array.isArray(payload.findings)) {
      errors.push('findings debe ser array.');
    } else {
      const allowedFindingKeys = new Set([
        'package',
        'installed_version',
        'advisory_id',
        'severity',
        'fixed_version',
        'detection_status',
        'applicability_status',
        'reviewed_by',
        'reviewed_at',
      ]);
      for (const [idx, finding] of payload.findings.entries()) {
        if (!isPlainObject(finding)) {
          errors.push(`findings[${idx}] debe ser objeto.`);
          continue;
        }
        for (const key of Object.keys(finding)) {
          if (!allowedFindingKeys.has(key)) errors.push(`findings[${idx}] propiedad no permitida: ${key}.`);
        }
        if (!isNonEmptyString(finding.package)) errors.push(`findings[${idx}].package requerido.`);
        if (!isNonEmptyString(finding.installed_version)) errors.push(`findings[${idx}].installed_version requerido.`);
        if (!isNonEmptyString(finding.advisory_id)) errors.push(`findings[${idx}].advisory_id requerido.`);
        if (!['LOW', 'MEDIUM', 'HIGH', 'CRITICAL', 'UNKNOWN'].includes(finding.severity)) {
          errors.push(`findings[${idx}].severity inválido.`);
        }
        if (!(finding.fixed_version === null || typeof finding.fixed_version === 'string')) {
          errors.push(`findings[${idx}].fixed_version inválido.`);
        }
        if (finding.detection_status !== 'match_detected') {
          errors.push(`findings[${idx}].detection_status debe ser "match_detected".`);
        }
        if (!['pending_review', 'applicable', 'not_applicable', 'fix_verified'].includes(finding.applicability_status)) {
          errors.push(`findings[${idx}].applicability_status inválido.`);
        }
      }
    }
    return { valid: errors.length === 0, errors };
  }

  return { valid: false, errors: [`Contrato desconocido: ${contractName}`] };
}

export function validateProtocol(rootDir) {
  const errors = [];
  const manifestPath = path.join(rootDir, 'experiments/i2/protocol-manifest.json');
  const obligationsPath = path.join(rootDir, 'experiments/i2/obligations.json');
  const casesPath = path.join(rootDir, 'experiments/i2/cases.json');
  const reservasPath = path.join(rootDir, 'experiments/reservas/cases.json');
  const componentsPath = path.join(rootDir, 'manifest/components.json');

  const manifest = readJson(manifestPath, errors);
  const obligationsDoc = readJson(obligationsPath, errors);
  const casesDoc = readJson(casesPath, errors);
  const reservasCases = readJson(reservasPath, errors);
  const components = readJson(componentsPath, errors);

  for (const rel of [
    'experiments/i2/contracts/technical-suite-report.schema.json',
    'experiments/i2/contracts/authorization-observation.schema.json',
    'experiments/i2/contracts/dependency-report.schema.json',
  ]) {
    const schema = readJson(path.join(rootDir, rel), errors);
    if (schema !== null) {
      for (const field of ['$schema', '$id', 'title', 'type', 'required', 'properties']) {
        if (!(field in schema)) {
          errors.push(`Esquema ${rel} sin campo obligatorio ${field}.`);
        }
      }
    }
  }

  if (!manifest || !obligationsDoc || !casesDoc || !reservasCases || !components) {
    return { valid: false, errors, summary: null };
  }

  // 1. Manifest baseline & SHAs
  if (manifest.schema_version !== '1.0.0') errors.push('manifest.schema_version debe ser "1.0.0".');
  if (manifest.frozen_before_first_run !== true) errors.push('manifest.frozen_before_first_run debe ser true.');
  if (manifest.hash_normalization !== 'utf8-lf') errors.push('manifest.hash_normalization debe ser "utf8-lf".');

  const rootBase = manifest.baseline_repositories?.root?.base_commit;
  if (!isPinnedSha(rootBase)) errors.push(`root.base_commit inválido o flotante: ${rootBase}`);

  for (const compName of ['backend', 'frontend']) {
    const manifestSha = manifest.baseline_repositories?.[compName]?.commit;
    const componentsSha = components.components?.[compName]?.commit;
    if (!isPinnedSha(manifestSha)) {
      errors.push(`baseline_repositories.${compName}.commit inválido o flotante: ${manifestSha}`);
    } else if (manifestSha !== componentsSha) {
      errors.push(`baseline_repositories.${compName}.commit (${manifestSha}) no coincide con manifest/components.json (${componentsSha}).`);
    }
  }

  const demoCommits = manifest.fixture_and_data_versions?.evaluated_demo_commits;
  if (!isPlainObject(demoCommits)) {
    errors.push('fixture_and_data_versions.evaluated_demo_commits requerido.');
  } else {
    for (const [label, sha] of Object.entries(demoCommits)) {
      if (!isPinnedSha(sha)) errors.push(`evaluated_demo_commits.${label} inválido o flotante: ${sha}`);
    }
  }

  // 2. Self-hash exclusion and SHA-256 verification
  if (!isPlainObject(manifest.inputs_sha256)) {
    errors.push('manifest.inputs_sha256 debe ser un objeto.');
  } else {
    if ('experiments/i2/protocol-manifest.json' in manifest.inputs_sha256) {
      errors.push('protocol-manifest.json no debe incluirse a sí mismo en inputs_sha256.');
    }
    for (const rel of EXPECTED_INPUT_PATHS) {
      const expectedHash = manifest.inputs_sha256[rel];
      if (typeof expectedHash !== 'string' || !SHA256_REGEX.test(expectedHash)) {
        errors.push(`Hash SHA-256 ausente o inválido en manifest.inputs_sha256 para ${rel}.`);
        continue;
      }
      const abs = path.join(rootDir, rel);
      if (!fs.existsSync(abs)) {
        errors.push(`Archivo referenciado en inputs_sha256 no existe: ${rel}.`);
        continue;
      }
      const actualHash = sha256Utf8Lf(abs);
      if (actualHash !== expectedHash) {
        errors.push(`Hash SHA-256 divergente para ${rel}: esperado=${expectedHash}, actual=${actualHash}.`);
      }
    }
  }

  // 3. Obligations & criteria validation
  const criteriaByCode = new Map();
  for (const criterion of obligationsDoc.criteria ?? []) {
    if (!isNonEmptyString(criterion.code)) {
      errors.push('Criterio sin code.');
      continue;
    }
    if (criteriaByCode.has(criterion.code)) {
      errors.push(`Criterio duplicado: ${criterion.code}.`);
    }
    criteriaByCode.set(criterion.code, criterion);

    if (isNonEmptyString(criterion.source_reference)) {
      const refPath = path.join(rootDir, stripFragment(criterion.source_reference));
      if (!fs.existsSync(refPath)) {
        errors.push(`source_reference inexistente en criterio ${criterion.code}: ${criterion.source_reference}`);
      }
    } else {
      errors.push(`Criterio ${criterion.code} sin source_reference.`);
    }
  }

  const obligationsByCode = new Map();
  const controlKeysSeen = new Set();
  for (const obl of obligationsDoc.obligations ?? []) {
    if (!isNonEmptyString(obl.code)) {
      errors.push('Obligación sin code.');
      continue;
    }
    if (obligationsByCode.has(obl.code)) {
      errors.push(`Obligación duplicada: ${obl.code}.`);
    }
    if (!criteriaByCode.has(obl.criterion_code)) {
      errors.push(`Obligación ${obl.code} referencia criterio inexistente: ${obl.criterion_code}.`);
    }
    obligationsByCode.set(obl.code, obl);

    if (obl.control_key !== null) {
      if (!VALID_CONTROL_KEYS.has(obl.control_key)) {
        errors.push(`Obligación ${obl.code} tiene control_key inválido: ${obl.control_key}.`);
      }
      controlKeysSeen.add(obl.control_key);
    }

    for (const field of ['label', 'dimension', 'expected_display', 'decisive_observation', 'evidence_expected', 'source_reference']) {
      if (!isNonEmptyString(obl[field])) {
        errors.push(`Obligación ${obl.code} sin campo obligatorio ${field}.`);
      }
    }

    if (isNonEmptyString(obl.source_reference)) {
      const refPath = path.join(rootDir, stripFragment(obl.source_reference));
      if (!fs.existsSync(refPath)) {
        errors.push(`source_reference inexistente en obligación ${obl.code}: ${obl.source_reference}`);
      }
    }
  }

  // Validate depends_on within the same criterion
  for (const obl of obligationsByCode.values()) {
    if (obl.depends_on !== null && obl.depends_on !== undefined) {
      const parent = obligationsByCode.get(obl.depends_on);
      if (!parent) {
        errors.push(`Obligación ${obl.code} depende de obligación inexistente: ${obl.depends_on}.`);
      } else if (parent.criterion_code !== obl.criterion_code) {
        errors.push(`Obligación ${obl.code} (${obl.criterion_code}) depende de ${obl.depends_on} de otro criterio (${parent.criterion_code}).`);
      }
    }
  }

  for (const requiredKey of VALID_CONTROL_KEYS) {
    if (!controlKeysSeen.has(requiredKey)) {
      errors.push(`Falta cubrir control_key en obligations.json: ${requiredKey}.`);
    }
  }

  // 4. Coordinator-only cases & reservas equivalence
  if (casesDoc.coordinator_only !== true) {
    errors.push('cases.json debe declarar coordinator_only: true.');
  }

  const embeddedReservas = casesDoc.reservas_regression?.cases;
  if (!Array.isArray(embeddedReservas) || embeddedReservas.length !== reservasCases.length) {
    errors.push('reservas_regression.cases no coincide en longitud con experiments/reservas/cases.json.');
  } else if (JSON.stringify(embeddedReservas) !== JSON.stringify(reservasCases)) {
    errors.push('reservas_regression.cases diverge de experiments/reservas/cases.json.');
  }

  const caseIdsSeen = new Set();
  const groupsSeen = new Set();
  const verdictsSeen = new Set();
  for (const testCase of casesDoc.cases ?? []) {
    if (!isNonEmptyString(testCase.case_id)) {
      errors.push('Caso sin case_id.');
      continue;
    }
    if (caseIdsSeen.has(testCase.case_id)) {
      errors.push(`case_id duplicado: ${testCase.case_id}.`);
    }
    caseIdsSeen.add(testCase.case_id);

    if (!VALID_ACCEPTANCE_GROUPS.has(testCase.acceptance_group)) {
      errors.push(`Caso ${testCase.case_id} tiene acceptance_group inválido: ${testCase.acceptance_group}.`);
    }
    groupsSeen.add(testCase.acceptance_group);

    if (!VALID_VERDICTS.has(testCase.expected_criterion_verdict)) {
      errors.push(`Caso ${testCase.case_id} tiene expected_criterion_verdict inválido: ${testCase.expected_criterion_verdict}.`);
    }
    verdictsSeen.add(testCase.expected_criterion_verdict);

    if (!VALID_COVERAGE.has(testCase.expected_coverage_status)) {
      errors.push(`Caso ${testCase.case_id} tiene expected_coverage_status inválido: ${testCase.expected_coverage_status}.`);
    }

    if (!VALID_BENCHMARK_ROLES.has(testCase.benchmark_role)) {
      errors.push(`Caso ${testCase.case_id} tiene benchmark_role inválido: ${testCase.benchmark_role}.`);
    }

    if (!Array.isArray(testCase.criteria_codes) || testCase.criteria_codes.length === 0) {
      errors.push(`Caso ${testCase.case_id} debe declarar criteria_codes.`);
    } else {
      for (const critCode of testCase.criteria_codes) {
        if (!criteriaByCode.has(critCode)) {
          errors.push(`Caso ${testCase.case_id} referencia criterio inexistente: ${critCode}.`);
        }
      }
    }

    if (!isPlainObject(testCase.expected_obligation_verdicts) || Object.keys(testCase.expected_obligation_verdicts).length === 0) {
      errors.push(`Caso ${testCase.case_id} debe declarar expected_obligation_verdicts.`);
    } else {
      for (const [oblCode, verdict] of Object.entries(testCase.expected_obligation_verdicts)) {
        if (!obligationsByCode.has(oblCode)) {
          errors.push(`Caso ${testCase.case_id} referencia obligación huérfana: ${oblCode}.`);
        }
        if (!VALID_VERDICTS.has(verdict)) {
          errors.push(`Caso ${testCase.case_id} asigna veredicto inválido (${verdict}) a ${oblCode}.`);
        }
        verdictsSeen.add(verdict);
      }
    }
  }

  for (const g of VALID_ACCEPTANCE_GROUPS) {
    if (!groupsSeen.has(g)) errors.push(`Falta grupo de aceptación ${g} en cases.json.`);
  }
  for (const v of VALID_VERDICTS) {
    if (!verdictsSeen.has(v)) errors.push(`Falta veredicto ${v} en cases.json.`);
  }

  // 5. Validate A3 metrics rules references and non-empty denominators
  const dims = manifest.metrics_rules?.dimensions;
  if (!isPlainObject(dims)) {
    errors.push('manifest.metrics_rules.dimensions requerido.');
  } else {
    for (const [dimName, rule] of Object.entries(dims)) {
      for (const listKey of ['positive_defect_cases', 'negative_control_cases', 'abstention_cases', 'coverage_gap_cases', 'attribution_mismatch_cases', 'consolidation_cases']) {
        if (!(listKey in rule)) continue;
        if (!Array.isArray(rule[listKey]) || rule[listKey].length === 0) {
          errors.push(`metrics_rules.dimensions.${dimName}.${listKey} no debe estar vacío.`);
          continue;
        }
        for (const id of rule[listKey]) {
          if (!caseIdsSeen.has(id)) {
            errors.push(`metrics_rules.dimensions.${dimName}.${listKey} referencia caso inexistente: ${id}.`);
          }
        }
      }
    }
  }

  if (manifest.metrics_rules?.wrong_commit_attributions_max !== 0) {
    errors.push('metrics_rules.wrong_commit_attributions_max debe ser 0.');
  }
  if (manifest.metrics_rules?.reproducibility?.clean_rounds !== 5) {
    errors.push('metrics_rules.reproducibility.clean_rounds debe ser 5.');
  }
  if (manifest.metrics_rules?.cost?.external_cost_usd_expected !== '0.0000') {
    errors.push('metrics_rules.cost.external_cost_usd_expected debe ser "0.0000".');
  }

  return {
    valid: errors.length === 0,
    errors,
    summary: {
      protocol_id: manifest.protocol_id,
      protocol_version: manifest.protocol_version,
      criteria_count: criteriaByCode.size,
      obligations_count: obligationsByCode.size,
      reservas_cases_count: Array.isArray(embeddedReservas) ? embeddedReservas.length : 0,
      i2_cases_count: caseIdsSeen.size,
      acceptance_groups: [...groupsSeen].sort(),
      control_keys: [...controlKeysSeen].sort(),
      verdicts_covered: [...verdictsSeen].sort(),
      inputs_verified: EXPECTED_INPUT_PATHS.length,
    },
  };
}

const isCli = process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href;
if (isCli) {
  const rootDir = process.argv[2] ? path.resolve(process.argv[2]) : process.cwd();
  const result = validateProtocol(rootDir);
  console.log(JSON.stringify(result, null, 2));
  process.exit(result.valid ? 0 : 1);
}
