/**
 * Builder modal smoke E2E (Phase G.1) — integrated.
 *
 * Light, non-fragile coverage of a declarative builder modal: open it from a
 * catalog screen, confirm the modal shell renders with a title and primary
 * actions, close it and confirm the screen stays functional. It NEVER creates
 * data, never saves and never changes any payload — open / close only.
 *
 * It runs in the integrated suite because the "Nova ..." action only appears
 * once the catalog screen has loaded from a live, seeded delfos-api (see
 * docs/e2e-web-testing.md §9). Assertions stay on stable semantic text, never
 * on canvas-only details. If the live API is unreachable the catalog never
 * exposes the create action and the test is skipped, not failed.
 */
import { test, expect } from '@playwright/test';

import {
  ROUTES,
  openApp,
  enableSemantics,
  accessibleText,
  clickSemanticByText,
} from '../support/flutter';
import { FORBIDDEN_PATTERNS } from '../support/sensitive';

test.describe('Builder modal smoke (integrated)', () => {
  test('opens the query builder modal, shows its shell and closes it', async ({
    page,
  }) => {
    const crashes: string[] = [];
    page.on('pageerror', (error) => crashes.push(error.message));

    // Query Definitions is the most stable declarative builder entry point.
    await openApp(page, ROUTES.queryDefinitions);
    await enableSemantics(page);
    await expect
      .poll(() => accessibleText(page), { timeout: 20_000 })
      .toMatch(/queries/i);

    // The "Nova query" action only renders when the catalog loaded from the
    // live API. Without it the create journey cannot be exercised — skip
    // rather than force a fragile assertion.
    const opened = await clickSemanticByText(page, 'Nova query');
    test.skip(
      !opened,
      'create action not available — needs a reachable seeded API',
    );

    // The modal shell must surface a title and the primary builder actions.
    await expect
      .poll(() => accessibleText(page), { timeout: 15_000 })
      .toMatch(/nova query declarativa/i);
    const modalText = await accessibleText(page);
    expect(modalText, 'builder modal exposes a confirm action').toMatch(
      /criar query/i,
    );
    expect(modalText, 'builder modal exposes a cancel action').toMatch(
      /cancelar/i,
    );

    // No secret leaks while the builder is on screen.
    for (const { name, pattern } of FORBIDDEN_PATTERNS) {
      expect(modalText, `builder modal must not expose ${name}`).not.toMatch(
        pattern,
      );
    }

    // Close it without saving — Cancel discards the declarative draft.
    const closed = await clickSemanticByText(page, 'Cancelar');
    expect(closed, 'cancel action was reachable').toBe(true);

    // The catalog screen stays functional after the modal is dismissed.
    await expect
      .poll(() => accessibleText(page), { timeout: 15_000 })
      .toMatch(/queries/i);

    expect(crashes, 'no uncaught JS errors during the builder journey').toEqual(
      [],
    );
  });
});
