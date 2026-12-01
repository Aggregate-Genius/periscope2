// Playwright functional tests for the example apps in tests/example/.
// Each app is started with tests/example/run_example.R, which runs it from the package source.

import { defineConfig, devices } from '@playwright/test';
import { apps, appUrl } from './tests/example/apps.mjs';

export default defineConfig({
  testDir: './tests/example',
  testMatch: '**/*.spec.mjs',
  // One worker: each app is a single R process, so a test that keeps the server
  // busy (such as the busy indicator's 2 second task) would slow other tests on it.
  fullyParallel: false,
  workers: 1,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [['list'], ['junit', { outputFile: 'test-results/junit.xml' }]] : 'list',
  use: {
    ...devices['Desktop Chrome'],
    viewport: { width: 1920, height: 1080 },
    trace: 'retain-on-failure',
  },
  webServer: Object.keys(apps).map((app) => ({
    command: `Rscript tests/example/run_example.R ${app} ${apps[app]}`,
    url: appUrl(app),
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
    stdout: 'ignore',
    stderr: 'pipe',
  })),
});
