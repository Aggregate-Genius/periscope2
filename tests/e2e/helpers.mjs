// Shared helpers for the e2e app tests.

import { expect } from '@playwright/test';
import { appUrl } from './apps.mjs';

// Opens a test app and waits until Shiny is connected and idle,
// and the waiter loading screen is gone.
export async function openApp(page, app) {
    await page.goto(appUrl(app));
    await page.waitForFunction(() => window.Shiny?.shinyapp?.isConnected());
    await expect(page.locator('.waiter-overlay')).toHaveCount(0, { timeout: 15_000 });
    await expect(page.locator('html')).not.toHaveClass(/shiny-busy/);
}

// Collects uncaught page errors and console warnings/errors from the moment it is called.
export function collectConsole(page) {
    const messages = { errors: [], warnings: [], pageErrors: [] };
    page.on('console', (msg) => {
        if (msg.type() === 'error') {
            messages.errors.push(msg.text());
        }
        if (msg.type() === 'warning') {
            messages.warnings.push(msg.text());
        }
    });
    page.on('pageerror', (error) => messages.pageErrors.push(error.message));
    return messages;
}
