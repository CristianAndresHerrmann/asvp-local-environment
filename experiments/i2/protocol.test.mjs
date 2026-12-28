import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, it } from 'node:test';
import { validateContractPayload, validateProtocol } from './validate-protocol.mjs';

const WORK_ROOT = process.cwd();

function copyFixtureWorkspace() {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'asvp-i2-test-'));
  const filesToCopy = [
    'manifest/components.json',
    'experiments/reservas/cases.json',
    'experiments/i2/protocol-manifest.json',
    'experiments/i2/obligations.json',
    'experiments/i2/cases.json',
    'experiments/i2/contracts/technical-suite-report.schema.json',
    'experiments/i2/contracts/authorization-observation.schema.json',
    'experiments/i2/contracts/dependency-report.schema.json',
    'docs/quality/BENCHMARKS.md',
    'docs/iterations/I1-01_PLAN_DE_VERIFICACION.md',
    'docs/iterations/I2_PLAN_DEL_INCREMENTO.md',
    'docs/iterations/I2-01_PROTOCOLO.md',
  ];

  for (const rel of filesToCopy) {
    const src = path.join(WORK_ROOT, rel);
    const dst = path.join(tmp, rel);
    fs.mkdirSync(path.dirname(dst), { recursive: true });
    fs.copyFileSync(src, dst);
  }
  return tmp;
}

describe('ASVP I2-01 protocol validator', () => {
  it('approves the frozen repository protocol with expected counts', () => {
    const result = validateProtocol(WORK_ROOT);
    assert.equal(result.valid, true, `Errores inesperados: ${result.errors.join(' | ')}`);
    assert.equal(result.summary.criteria_count, 5);
    assert.equal(result.summary.obligations_count, 16);
    assert.equal(result.summary.reservas_cases_count, 10);
    assert.equal(result.summary.i2_cases_count, 19);
    assert.deepEqual(result.summary.acceptance_groups, ['A', 'B', 'C', 'D', 'E', 'F']);
    assert.deepEqual(result.summary.control_keys, [
      'authorization',
      'coupon_sequential',
      'dependencies',
      'technical_suite',
    ]);
    assert.deepEqual(result.summary.verdicts_covered, [
      'blocked',
      'failed',
      'inconclusive',
      'not_covered',
      'passed',
    ]);
  });

  it('rejects orphan obligations, floating SHAs, invalid verdicts, and tampered SHA-256 hashes', () => {
    // Orphan obligation
    const tmp1 = copyFixtureWorkspace();
    try {
      const casesPath = path.join(tmp1, 'experiments/i2/cases.json');
      const casesDoc = JSON.parse(fs.readFileSync(casesPath, 'utf8'));
      casesDoc.cases[0].expected_obligation_verdicts['ORPHAN-99.1'] = 'passed';
      fs.writeFileSync(casesPath, JSON.stringify(casesDoc, null, 2));
      const res = validateProtocol(tmp1);
      assert.equal(res.valid, false);
      assert.ok(res.errors.some((e) => e.includes('ORPHAN-99.1')));
      assert.ok(res.errors.some((e) => e.includes('Hash SHA-256 divergente')));
    } finally {
      fs.rmSync(tmp1, { recursive: true, force: true });
    }

    // Floating SHA
    const tmp2 = copyFixtureWorkspace();
    try {
      const manifestPath = path.join(tmp2, 'experiments/i2/protocol-manifest.json');
      const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
      manifest.baseline_repositories.backend.commit = 'development';
      fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2));
      const res = validateProtocol(tmp2);
      assert.equal(res.valid, false);
      assert.ok(res.errors.some((e) => e.includes('inválido o flotante')));
    } finally {
      fs.rmSync(tmp2, { recursive: true, force: true });
    }

    // Invalid verdict
    const tmp3 = copyFixtureWorkspace();
    try {
      const casesPath = path.join(tmp3, 'experiments/i2/cases.json');
      const casesDoc = JSON.parse(fs.readFileSync(casesPath, 'utf8'));
      casesDoc.cases[1].expected_criterion_verdict = 'maybe';
      fs.writeFileSync(casesPath, JSON.stringify(casesDoc, null, 2));
      const res = validateProtocol(tmp3);
      assert.equal(res.valid, false);
      assert.ok(res.errors.some((e) => e.includes('expected_criterion_verdict inválido')));
    } finally {
      fs.rmSync(tmp3, { recursive: true, force: true });
    }

    // Reservas divergence
    const tmp4 = copyFixtureWorkspace();
    try {
      const casesPath = path.join(tmp4, 'experiments/i2/cases.json');
      const casesDoc = JSON.parse(fs.readFileSync(casesPath, 'utf8'));
      casesDoc.reservas_regression.cases[0][3] = 'fallido';
      fs.writeFileSync(casesPath, JSON.stringify(casesDoc, null, 2));
      const res = validateProtocol(tmp4);
      assert.equal(res.valid, false);
      assert.ok(res.errors.some((e) => e.includes('reservas_regression.cases diverge')));
    } finally {
      fs.rmSync(tmp4, { recursive: true, force: true });
    }
  });
});

describe('ASVP I2-01 shared JSON contracts', () => {
  const validSha = 'a1b2c3d4e5f60718293a4b5c6d7e8f9012345678';
  const validSha256 = '0'.repeat(64);

  it('validates technical-suite-report v1.0.0 (retrocompatible) and v1.1.0 payloads', () => {
    const v100 = {
      schema_version: '1.0.0',
      tool: 'fixture-phpunit-suite',
      scope: 'coupon-domain',
      commit_sha: validSha,
      status: 'passed',
      summary: { total: 4, passed: 4, failed: 0 },
      captured_at: '2026-12-28T12:00:00Z',
    };
    assert.equal(validateContractPayload('technical-suite-report', v100).valid, true);

    const v110 = {
      ...v100,
      schema_version: '1.1.0',
      tool: 'node-test-fixture-suite',
      tool_version: '24.24.0',
      command: 'node --test /app/tests/fixture.test.mjs',
      cases: [{ id: 'T1', name: 'aplica cupón una vez', status: 'passed', duration_ms: 12 }],
    };
    assert.equal(validateContractPayload('technical-suite-report', v110).valid, true);

    const v110MissingCommand = { ...v110 };
    delete v110MissingCommand.command;
    const res = validateContractPayload('technical-suite-report', v110MissingCommand);
    assert.equal(res.valid, false);
    assert.ok(res.errors.some((e) => e.includes('command')));
  });

  it('validates authorization-observation payloads and enforces independent scenarios', () => {
    const authOk = {
      schema_version: '1.0.0',
      policy_id: 'AUTH-01',
      policy_revision: 1,
      commit_sha: validSha,
      resource: { type: 'order', id: 'P-01', initial_state: 'open' },
      operation: 'void_order',
      role_executions: [
        {
          scenario_id: 'scen-sup-1',
          role: 'supervisor',
          initial_read_state: 'open',
          business_result: 'allowed',
          after_read_state: 'voided',
          read_incomplete: false,
          evidence_codes: ['AUTH-SUP-BEFORE', 'AUTH-SUP-REQ', 'AUTH-SUP-AFTER'],
        },
        {
          scenario_id: 'scen-usr-1',
          role: 'ordinary_user',
          initial_read_state: 'open',
          business_result: 'denied',
          after_read_state: 'open',
          read_incomplete: false,
          evidence_codes: ['AUTH-USR-BEFORE', 'AUTH-USR-REQ', 'AUTH-USR-AFTER'],
        },
      ],
      captured_at: '2026-12-28T12:05:00Z',
    };
    assert.equal(validateContractPayload('authorization-observation', authOk).valid, true);

    const authSharedScenario = structuredClone(authOk);
    authSharedScenario.role_executions[1].scenario_id = 'scen-sup-1';
    const res = validateContractPayload('authorization-observation', authSharedScenario);
    assert.equal(res.valid, false);
    assert.ok(res.errors.some((e) => e.includes('independientes')));
  });

  it('validates dependency-report payloads for affected, fixed, and blocked scans', () => {
    const affected = {
      schema_version: '1.0.0',
      commit_sha: '1111111111111111111111111111111111111111',
      lockfile: {
        path: 'fixtures/dependencies/affected/package-lock.json',
        ecosystem: 'npm',
        sha256: validSha256,
        treated_as_data_only: true,
      },
      tool: 'trivy-fs',
      tool_version: '0.77.0',
      advisory_source: {
        name: 'trivy-vulnerability-db',
        db_updated_at: '2026-12-28T00:00:00Z',
        available: true,
      },
      execution_status: 'completed',
      block_reason: null,
      findings: [
        {
          package: 'minimist',
          installed_version: '1.2.5',
          advisory_id: 'CVE-2021-44906',
          severity: 'CRITICAL',
          fixed_version: '1.2.6',
          detection_status: 'match_detected',
          applicability_status: 'pending_review',
        },
      ],
      captured_at: '2026-12-28T12:10:00Z',
    };
    assert.equal(validateContractPayload('dependency-report', affected).valid, true);

    const fixed = {
      ...affected,
      commit_sha: '2222222222222222222222222222222222222222',
      lockfile: { ...affected.lockfile, path: 'fixtures/dependencies/fixed/package-lock.json' },
      findings: [],
    };
    assert.equal(validateContractPayload('dependency-report', fixed).valid, true);

    const blockedNoReason = {
      ...fixed,
      advisory_source: { name: 'trivy-vulnerability-db', db_updated_at: null, available: false },
      execution_status: 'blocked',
      block_reason: null,
    };
    const res = validateContractPayload('dependency-report', blockedNoReason);
    assert.equal(res.valid, false);
    assert.ok(res.errors.some((e) => e.includes('block_reason')));

    const blockedValid = {
      ...blockedNoReason,
      block_reason: 'Base de avisos no disponible en ejecución sin red.',
    };
    assert.equal(validateContractPayload('dependency-report', blockedValid).valid, true);
  });
});
