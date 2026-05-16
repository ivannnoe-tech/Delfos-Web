import { test, expect } from '@playwright/test';

import {
  ROUTES,
  RouteKey,
  openApp,
  enableSemantics,
  accessibleText,
} from '../support/flutter';
import { FORBIDDEN_PATTERNS } from '../support/sensitive';

// Every reachable route is scanned for leaked secret values.
const SCANNED_ROUTES: RouteKey[] = [
  'home',
  'apiStatus',
  'connections',
  'credentials',
  'fieldMappings',
  'datasets',
  'queryDefinitions',
  'dashboardDefinitions',
  'reportDefinitions',
  'executionRequests',
];

test.describe('Visual security', () => {
  for (const key of SCANNED_ROUTES) {
    test(`route "${key}" does not render secrets`, async ({ page }) => {
      await openApp(page, ROUTES[key]);
      await enableSemantics(page);
      const text = await accessibleText(page);

      for (const { name, pattern } of FORBIDDEN_PATTERNS) {
        expect(text, `route "${key}" must not expose ${name}`).not.toMatch(pattern);
      }
    });
  }
});
