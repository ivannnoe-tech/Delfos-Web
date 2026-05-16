import { test, expect } from '@playwright/test';

import { openApp, enableSemantics, accessibleText } from '../support/flutter';

test.describe('App boot', () => {
  test('home page mounts with the base layout and no crash', async ({ page }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    await openApp(page, '/');
    await expect(page.locator('flutter-view')).toBeAttached();

    await enableSemantics(page);

    // The home page content rendered inside the base layout.
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toContain('Base técnica');

    // The app shell brand (topbar/sidebar) is present.
    const text = await accessibleText(page);
    expect(text, 'shell brand should be rendered').toContain('Delfos Analytics');

    expect(crashes, 'no uncaught JS errors at boot').toEqual([]);
  });
});
