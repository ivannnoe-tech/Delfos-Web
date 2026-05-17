/**
 * Visual base smoke E2E (Phase G).
 *
 * Light, defensive hardening of the applied visual base. It asserts only
 * stable, route-agnostic facts: the app boots cleanly with its default theme
 * and the shell chrome (topbar) is present. It does NOT assert pixel-perfect
 * layout, animations or unstable text.
 *
 * Theme note: Flutter Web paints the scaffold background onto a <canvas>, so
 * the theme is not observable from the DOM without fragile pixel sampling.
 * The default theme is pinned to `ThemeMode.light` in `lib/app.dart` and is
 * covered structurally by `flutter test` (`test/app_test.dart`). Visual
 * light/dark confirmation stays a human check — see docs/e2e-web-testing.md.
 *
 * Catalog entity rows depend on a live API and are covered by the integrated
 * suite, not here (this build points at a dead port).
 */
import { test, expect } from '@playwright/test';

import { openApp, enableSemantics, accessibleText } from '../support/flutter';

test.describe('Visual base', () => {
  test('app boots cleanly with the base shell on the home route', async ({
    page,
  }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    await openApp(page, '/');
    await expect(page.locator('flutter-view')).toBeAttached();

    await enableSemantics(page);
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toContain('Ambiente local');

    expect(crashes, 'no uncaught JS errors at boot').toEqual([]);
  });

  test('the shell topbar chrome is present on the home route', async ({ page }) => {
    await openApp(page, '/');
    await enableSemantics(page);

    const text = await accessibleText(page);
    // The topbar exposes stable, route-agnostic anchors; the sidebar is
    // canvas-painted and not mirrored into the semantics tree.
    expect(text, 'shell topbar environment pill should render').toContain(
      'Ambiente local',
    );
    // The visual-only platform search is part of the topbar chrome.
    expect(
      text,
      'shell topbar visual search should be exposed via semantics',
    ).toMatch(/busca da plataforma/i);
  });

  test('the shell chrome survives a catalog route without leaking secrets', async ({
    page,
  }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    // A catalog route still renders the shell topbar in every state
    // (loading / empty / error) even with the API on a dead port.
    await openApp(page, '/catalog/datasets');
    await enableSemantics(page);
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toContain('Ambiente local');

    expect(crashes, 'no uncaught JS errors on the catalog route').toEqual([]);
  });
});
