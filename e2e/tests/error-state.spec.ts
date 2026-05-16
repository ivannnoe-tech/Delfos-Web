import { test, expect } from '@playwright/test';

import { ROUTES, openApp, enableSemantics, accessibleText } from '../support/flutter';
import { FORBIDDEN_PATTERNS } from '../support/sensitive';

test.describe('Safe error state', () => {
  test('catalog screen with an unreachable API stays safe and does not crash', async ({
    page,
  }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    // The E2E build points API_URL at a dead port: catalog fetches all fail.
    await openApp(page, ROUTES.connections);
    await enableSemantics(page);

    // The page scaffold keeps rendering its title across loading/error states.
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toMatch(/fontes de dados/i);
    const text = await accessibleText(page);

    // Raw error text must never leak secrets or connection strings.
    for (const { name, pattern } of FORBIDDEN_PATTERNS) {
      expect(text, `error text must not expose ${name}`).not.toMatch(pattern);
    }

    expect(crashes, 'no uncaught JS errors in the error state').toEqual([]);
  });
});
