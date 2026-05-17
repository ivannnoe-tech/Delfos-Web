/**
 * Integrated API + Web smoke E2E.
 *
 * Runs against a Flutter Web build wired to a locally running delfos-api with
 * demo seed data (see docs/e2e-web-testing.md for the runbook). It validates
 * that the real client -> API path renders coherent screens — without
 * asserting specific seed rows, which would be brittle. No production, no real
 * secrets, no real connector execution.
 */
import { test, expect } from '@playwright/test';

import { ROUTES, openApp, enableSemantics, accessibleText } from '../support/flutter';
import { FORBIDDEN_PATTERNS, REAL_EXECUTION_PATTERNS } from '../support/sensitive';

// Main catalog/runtime routes plus a stable title the page scaffold renders
// in every state (loading, empty, error and data).
const MAIN_ROUTES: { key: string; path: string; title: RegExp }[] = [
  { key: 'connections', path: ROUTES.connections, title: /fontes de dados/i },
  { key: 'credentials', path: ROUTES.credentials, title: /credenciais/i },
  { key: 'fieldMappings', path: ROUTES.fieldMappings, title: /de-para de campos/i },
  { key: 'datasets', path: ROUTES.datasets, title: /datasets/i },
  { key: 'queryDefinitions', path: ROUTES.queryDefinitions, title: /queries/i },
  { key: 'dashboardDefinitions', path: ROUTES.dashboardDefinitions, title: /dashboards/i },
  { key: 'reportDefinitions', path: ROUTES.reportDefinitions, title: /relat[oó]rios/i },
  { key: 'executionRequests', path: ROUTES.executionRequests, title: /execu[cç][oõ]es/i },
];

test.describe('Integrated API + Web smoke', () => {
  test('app boots and renders the base layout against the live API', async ({ page }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    await openApp(page, '/');
    await expect(page.locator('flutter-view')).toBeAttached();

    await enableSemantics(page);
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toContain('Base técnica');

    expect(crashes, 'no uncaught JS errors at boot').toEqual([]);
  });

  for (const route of MAIN_ROUTES) {
    test(`route "${route.key}" loads a coherent screen from the live API`, async ({ page }) => {
      const crashes: string[] = [];
      page.on('pageerror', (error) => crashes.push(error.message));

      await openApp(page, route.path);
      expect(page.url(), 'router resolved the route').toContain(`#${route.path}`);

      await enableSemantics(page);
      // The page scaffold title renders whether the API returned data, an
      // empty list or a safe error — all are coherent integrated states.
      await expect
        .poll(() => accessibleText(page), { timeout: 20_000 })
        .toMatch(route.title);
      const text = await accessibleText(page);

      // No secret ever leaks, regardless of the API response.
      for (const { name, pattern } of FORBIDDEN_PATTERNS) {
        expect(text, `route "${route.key}" must not expose ${name}`).not.toMatch(pattern);
      }

      expect(crashes, 'no uncaught JS errors during navigation').toEqual([]);
    });
  }

  test('runtime screen does not imply real connector execution', async ({ page }) => {
    await openApp(page, ROUTES.executionRequests);
    await enableSemantics(page);
    const text = await accessibleText(page);

    expect(text, 'runtime route rendered').toMatch(/execu[cç][oõ]es/i);
    for (const pattern of REAL_EXECUTION_PATTERNS) {
      expect(
        text,
        `runtime screen must not claim a real execution: ${pattern}`,
      ).not.toMatch(pattern);
    }
  });

  test('a catalog screen renders a coherent body below the page header', async ({
    page,
  }) => {
    // Datasets is the canonical catalog screen (entity rows / detail panel).
    // Against the live seeded API it should render either the demo entity
    // rows or one of the canonical states — never a blank body. Specific
    // seed rows are NOT asserted (that would be brittle); only the presence
    // of coherent content beyond the page title.
    await openApp(page, ROUTES.datasets);
    await enableSemantics(page);
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toMatch(/datasets/i);

    const text = await accessibleText(page);
    // A coherent screen surfaces entity content OR a canonical state phrase;
    // any of these is a valid integrated outcome.
    const hasCoherentBody =
      /campos|sync|dataset[^s]|nenhum|sem resultados|carregando|falha|n[aã]o foi poss[ií]vel/i.test(
        text,
      );
    expect(
      hasCoherentBody,
      'catalog screen should render entity content or a canonical state',
    ).toBe(true);

    // No secret ever leaks regardless of the seed content.
    for (const { name, pattern } of FORBIDDEN_PATTERNS) {
      expect(text, `datasets screen must not expose ${name}`).not.toMatch(pattern);
    }
  });
});
