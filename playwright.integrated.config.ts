import { defineConfig, devices } from '@playwright/test';

// Integrated API + Web smoke E2E.
//
// Unlike `playwright.config.ts` (static build pointed at a dead port), this
// config exercises a Flutter Web build wired to a LOCALLY running delfos-api
// with demo seed data. This config only SERVES the build — it does not start
// the API. See docs/e2e-web-testing.md for the runbook (start API + seed +
// build web). No production, no real secrets.
const PORT = 4174;
const isCI = !!process.env.CI;

export default defineConfig({
  testDir: './e2e/integrated',
  fullyParallel: false,
  forbidOnly: isCI,
  retries: isCI ? 2 : 0,
  workers: 1,
  timeout: 60_000,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: `http://127.0.0.1:${PORT}`,
    viewport: { width: 1280, height: 800 },
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'], viewport: { width: 1280, height: 800 } },
    },
  ],
  webServer: {
    command: `node e2e/support/static-server.mjs ${PORT}`,
    url: `http://127.0.0.1:${PORT}`,
    reuseExistingServer: !isCI,
    timeout: 30_000,
  },
});
