import { test, expect } from '@playwright/test';

import { openApp, enableSemantics, accessibleText } from '../support/flutter';

test.describe('App boot', () => {
  test('home page mounts with the base layout and no crash', async ({ page }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    await openApp(page, '/');
    await expect(page.locator('flutter-view')).toBeAttached();

    await enableSemantics(page);

    // The home page content rendered inside the base layout. The catalog
    // hub title is the stable anchor — present even when the API is
    // unavailable (the page still renders its scaffold + error state).
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toContain('Catálogo Analítico');

    // The app shell top bar is present (its environment badge is the stable
    // semantics anchor; the sidebar is canvas-painted, not in the a11y tree).
    const text = await accessibleText(page);
    expect(text, 'shell top bar should be rendered').toContain('Ambiente local');

    expect(crashes, 'no uncaught JS errors at boot').toEqual([]);
  });
});
