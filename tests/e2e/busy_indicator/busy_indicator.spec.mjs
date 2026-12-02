// Baseline tests for the header busy indicator.

import { test, expect } from '@playwright/test';
import { openApp } from '../helpers.mjs';

// The indicator's CSS gives it zero width (its content overflows the box, so the header
// title doesn't move), which Playwright counts as not visible. So check its display instead.
const indicator = (page) => page.locator('div.periscope-busy-ind');
const expectShown = (page, options) => expect(indicator(page)).not.toHaveCSS('display', 'none', options);
const expectHidden = (page, options) => expect(indicator(page)).toHaveCSS('display', 'none', options);

test.describe('busy indicator', () => {
    test.beforeEach(async ({ page }) => {
        await openApp(page, 'busy_indicator');
    });

    test('is hidden while the app is idle', async ({ page }) => {
        await expectHidden(page);
    });

    test('shows during a long task and hides when it finishes', async ({ page }) => {
        await page.click('#long_task');
        await expectShown(page, { timeout: 1500 });
        await expect(page.locator('#tasks_done')).toHaveText('1', { timeout: 5000 });
        await expectHidden(page);
    });

    test('does not show for a short task', async ({ page }) => {
        // Record whether the indicator becomes visible at any point while the task runs
        await page.evaluate(() => {
            window.busyIndicatorShown = false;
            const element = document.querySelector('div.periscope-busy-ind');
            new MutationObserver(() => {
                if (getComputedStyle(element).display !== 'none') {
                    window.busyIndicatorShown = true;
                }
            }).observe(element, { attributes: true, attributeFilter: ['style'] });
        });

        await page.click('#short_task');
        await expect(page.locator('#tasks_done')).toHaveText('1');
        await page.waitForTimeout(500);

        expect(await page.evaluate(() => window.busyIndicatorShown)).toBe(false);
    });
});
