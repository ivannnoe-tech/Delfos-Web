import { defineConfig, devices } from '@playwright/test';

// Browser smoke E2E for the Flutter Web app. Runs against a static build
// served locally. No production, no real API, no real secrets.
const PORT = 4173;
const isCI = !!process.env.CI;

export default defineConfig({
  testDir: './e2e/tests',
  fullyParallel: false,
  forbidOnly: isCI,
  // Moderate retries only in CI to absorb Flutter Web cold-start jitter.
  retries: isCI ? 2 : 0,
  // workers=1 keeps the smoke layer deterministic and reproducible.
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
