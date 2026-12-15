// Vitest configuration for the unit tests of the package JavaScript, in tests/js/.
// Run with `npm run test:unit`.

import { defineConfig } from 'vitest/config';

export default defineConfig({
    test: {
        // Only the unit tests. Without this, Vitest would also pick up the Playwright tests in tests/e2e/.
        include: ['tests/js/**/*.test.mjs'],
        // periscope2.js runs in the browser, so the tests run in a simulated one (jsdom).
        // setup.mjs adds jQuery and Bootstrap to it, as in an app.
        environment: 'jsdom',
        setupFiles: ['tests/js/setup.mjs'],
        reporters: process.env.CI
            ? ['default', ['junit', { outputFile: 'test-results/vitest-junit.xml' }]]
            : ['default'],
    },
});
