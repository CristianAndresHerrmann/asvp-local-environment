import { expect, test } from '@playwright/test';

test.describe('ASVP I1-03 HTTP/Inertia/React integration', () => {
  test('renders Home with Laravel props, navigates via Inertia to Smoke Runs, and inspects persisted evidence', async ({
    page,
  }) => {
    await page.goto('/');

    await expect(page.getByRole('heading', { name: /ASVP · Entorno base/i })).toBeVisible();
    await expect(page.getByTestId('env-laravel-version')).toContainText('13.');
    await expect(page.getByTestId('env-php-version')).toContainText('8.5.');

    // Verify Tailwind CSS compiled bundle is loaded (no Vite dev client)
    const viteClientScripts = await page.locator('script[src*="@vite/client"]').count();
    expect(viteClientScripts).toBe(0);

    // Navigate via Inertia <Link> without full page reload
    await page.getByRole('link', { name: 'Smoke técnico', exact: true }).click();
    await expect(page).toHaveURL(/\/smoke-runs$/);
    await expect(page.getByRole('heading', { name: /Corridas técnicas de smoke/i })).toBeVisible();

    const firstDetailLink = page.getByTestId('smoke-run-detail-link').first();
    await expect(firstDetailLink).toBeVisible();
    await firstDetailLink.click();

    await expect(page).toHaveURL(/\/smoke-runs\/[0-9a-f-]+$/i);
    await expect(page.getByTestId('run-execution-status')).toBeVisible();
    await expect(page.getByTestId('run-criterion-verdict')).toBeVisible();
    await expect(page.getByTestId('evidence-integrity-badge')).toContainText('Integridad verificada');
  });
});
