import { test, expect } from '@playwright/test';

import { ROUTES, openApp, enableSemantics, accessibleText } from '../support/flutter';
import { REAL_EXECUTION_PATTERNS } from '../support/sensitive';

test.describe('Runtime foundation', () => {
  test('execution requests screen does not imply real connector execution', async ({
    page,
  }) => {
    await openApp(page, ROUTES.executionRequests);
    await enableSemantics(page);
    const text = await accessibleText(page);

    // The runtime route is reachable (foundation screen, not real execution).
    expect(text, 'runtime route rendered').toMatch(/execuç/i);

    for (const pattern of REAL_EXECUTION_PATTERNS) {
      expect(
        text,
        `runtime screen must not claim a real execution: ${pattern}`,
      ).not.toMatch(pattern);
    }
  });
});
