import { test, expect } from '@playwright/test';

import { ROUTES, openApp, enableSemantics, accessibleText } from '../support/flutter';

// Each main route plus a stable title pattern that its page scaffold renders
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

test.describe('Main navigation', () => {
  for (const route of MAIN_ROUTES) {
    test(`route "${route.key}" loads without breaking`, async ({ page }) => {
      const crashes: string[] = [];
      page.on('pageerror', (error) => crashes.push(error.message));

      await openApp(page, route.path);
      expect(page.url(), 'router resolved the route').toContain(`#${route.path}`);
      await expect(page.locator('flutter-view')).toBeAttached();

      await enableSemantics(page);
      await expect
        .poll(() => accessibleText(page), { timeout: 20_000 })
        .toMatch(route.title);

      expect(crashes, 'no uncaught JS errors during navigation').toEqual([]);
    });
  }
});
