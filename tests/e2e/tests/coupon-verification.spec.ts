import { expect, test } from '@playwright/test';

const COMMIT_EVALUATED = 'a1b2c3d4e5f60718293a4b5c6d7e8f9012345678';
const COMMIT_OTHER = 'ffeeddccbbaa99887766554433221100ffeeddcc';

test.describe('ASVP I1-04 End-to-End Coupon Verification Flow', () => {
  test('executes manual vs document runs, compares equivalent outcomes, detects ARS 8000 defect, and checks suite commit compatibility', async ({
    page,
    request,
  }) => {
    test.setTimeout(60000);
    // 1. Navigate from Home to Projects and create a project
    await page.goto('/');
    await page.getByRole('link', { name: 'Ir a Proyectos y Verificaciones' }).click();
    await expect(page).toHaveURL(/\/projects$/);

    await page.getByLabel('Nombre del proyecto').fill('Comercio E2E I1-04');
    await page.getByLabel('Repositorio identificado').fill('asvp-coupon-fixture');
    await page.getByTestId('create-project-submit').click();

    await expect(page).toHaveURL(/\/projects\/[0-9a-f-]+$/i);
    const projectUrl = page.url();

    // 2. Launch Manual run (control_ok -> ARS 9.000)
    await page.getByTestId('new-verification-link').click();
    await expect(page).toHaveURL(/\/projects\/[0-9a-f-]+\/runs\/create$/i);

    await page.getByTestId('source-type-manual').check();
    await page.getByTestId('confirmed-by-input').fill('Revisor Manual E2E');
    await page.getByTestId('commit-sha-input').fill(COMMIT_EVALUATED);
    await page.getByTestId('fixture-variant-select').selectOption('control_ok');
    await page.getByTestId('launch-verification-btn').click();

    await expect(page).toHaveURL(/\/runs\/[0-9a-f-]+$/i);
    await expect(page.getByTestId('run-execution-status')).toContainText('completed', {
      timeout: 20000,
    });
    await expect(page.getByTestId('run-criterion-verdict')).toContainText('passed');
    await expect(page.getByTestId('obligation-row-CUP-01.4')).toContainText('ARS 9.000');
    await expect(page.getByTestId('run-metrics')).toContainText('USD 0.0000');
    await expect(page.getByTestId('evidence-integrity-E4')).toContainText('Integridad verificada');

    // 3. Launch Ticket/Document run (control_ok -> ARS 9.000)
    await page.goto(`${projectUrl}/runs/create`);
    await page.getByTestId('load-demo-ticket-btn').click();
    await page.getByTestId('confirmed-by-input').fill('Revisor Documental E2E');
    await page.getByTestId('commit-sha-input').fill(COMMIT_EVALUATED);
    await page.getByTestId('fixture-variant-select').selectOption('control_ok');
    await page.getByTestId('launch-verification-btn').click();

    await expect(page).toHaveURL(/\/runs\/[0-9a-f-]+$/i);
    await expect(page.getByTestId('run-execution-status')).toContainText('completed', {
      timeout: 20000,
    });
    await expect(page.getByTestId('run-criterion-verdict')).toContainText('passed');
    await expect(page.getByTestId('criterion-source-type')).toContainText('Ticket / Documento');

    // 4. Compare manual vs document runs
    await page.goto(projectUrl);
    await page.getByTestId('compare-runs-link').click();
    await expect(page).toHaveURL(/\/projects\/[0-9a-f-]+\/compare/i);
    await expect(page.getByTestId('comparison-equivalence-banner')).toContainText(
      'Veredictos y observaciones equivalentes',
    );

    // 5. Launch defect_side_effect run (second use rejected, total drops to ARS 8.000)
    await page.goto(`${projectUrl}/runs/create`);
    await page.getByTestId('source-type-manual').check();
    await page.getByTestId('confirmed-by-input').fill('Revisor Defecto E2E');
    await page.getByTestId('commit-sha-input').fill(COMMIT_EVALUATED);
    await page.getByTestId('fixture-variant-select').selectOption('defect_side_effect');
    await page.getByTestId('launch-verification-btn').click();

    await expect(page).toHaveURL(/\/runs\/[0-9a-f-]+$/i);
    const defectRunUrl = page.url();
    await expect(page.getByTestId('run-execution-status')).toContainText('completed', {
      timeout: 20000,
    });
    await expect(page.getByTestId('run-criterion-verdict')).toContainText('failed');
    await expect(page.getByTestId('obligation-row-CUP-01.3')).toContainText('passed');
    await expect(page.getByTestId('obligation-row-CUP-01.4')).toContainText('failed');
    await expect(page.getByTestId('obligation-row-CUP-01.4')).toContainText('ARS 8.000');
    await expect(page.getByTestId('run-commit-sha')).toContainText(COMMIT_EVALUATED);

    // 6. Import incompatible suite report (different commit SHA)
    const incompatibleReport = JSON.stringify({
      schema_version: '1.0.0',
      tool: 'fixture-phpunit-suite',
      scope: 'coupon-domain',
      commit_sha: COMMIT_OTHER,
      status: 'passed',
      summary: { total: 12, passed: 12, failed: 0 },
      captured_at: '2026-12-14T13:05:00Z',
    });

    await page.getByTestId('import-report-json-input').fill(incompatibleReport);
    await page.getByTestId('import-report-submit').click();

    await expect(page.getByTestId('evidence-compat-SUITE-1')).toContainText('Commit incompatible');
    await expect(page.getByTestId('coverage-control-technical_suite')).toContainText('not_covered');

    // 7. Import compatible suite report (exact commit SHA)
    const compatibleReport = JSON.stringify({
      schema_version: '1.0.0',
      tool: 'fixture-phpunit-suite',
      scope: 'coupon-domain',
      commit_sha: COMMIT_EVALUATED,
      status: 'passed',
      summary: { total: 12, passed: 12, failed: 0 },
      captured_at: '2026-12-14T13:06:00Z',
    });

    await page.getByTestId('import-report-json-input').fill(compatibleReport);
    await page.getByTestId('import-report-submit').click();

    await expect(page.getByTestId('evidence-compat-SUITE-2')).toContainText('Commit compatible');
    await expect(page.getByTestId('coverage-control-technical_suite')).toContainText('covered');
    await expect(page.getByTestId('run-criterion-verdict')).toContainText('failed');
    await expect(page.getByTestId('coverage-control-authorization')).toContainText('not_covered');
    await expect(page.getByTestId('coverage-control-dependencies')).toContainText('not_covered');

    // 8. Verify manifest endpoint returns valid JSON
    const defectRunId = defectRunUrl.split('/').pop();
    const manifestResp = await request.get(`/runs/${defectRunId}/manifest`);
    expect(manifestResp.status()).toBe(200);
    const manifestJson = await manifestResp.json();
    expect(manifestJson.run.id).toBe(defectRunId);
    expect(manifestJson.run.commit_sha).toBe(COMMIT_EVALUATED);
  });
});
