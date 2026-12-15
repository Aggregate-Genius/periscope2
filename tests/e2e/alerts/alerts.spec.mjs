// Baseline tests for alerts created with createPSAlert().
// Tests marked test.fail() check the correct behavior of a known bug, named in the marker's reason.
// They pass while the bug is there. Remove the marker when the bug is fixed.

import { test, expect } from '@playwright/test';
import { openApp, collectConsole } from '../helpers.mjs';

const cases = [
    {
        button: 'btn_primary',
        target: 'alert_primary',
        status: 'primary',
        icon: 'fa-info',
        title: 'Primary',
        closable: true,
        content: 'Primary alert content',
    },
    {
        button: 'btn_success',
        target: 'alert_success',
        status: 'success',
        icon: 'fa-check',
        title: 'Success',
        closable: true,
        content: 'Success alert content',
    },
    {
        button: 'btn_info',
        target: 'alert_info',
        status: 'info',
        icon: 'fa-info',
        title: 'Info',
        closable: true,
        content: 'Info alert content',
    },
    {
        button: 'btn_warning',
        target: 'alert_warning',
        status: 'warning',
        icon: 'fa-warning',
        title: 'Warning',
        closable: true,
        content: 'Warning alert content',
    },
    {
        button: 'btn_danger',
        target: 'alert_danger',
        status: 'danger',
        icon: 'fa-ban',
        title: 'Danger',
        closable: true,
        content: 'Danger alert content',
    },
    {
        button: 'btn_untitled',
        target: 'alert_untitled',
        status: 'info',
        icon: 'fa-info',
        title: null,
        closable: true,
        content: 'Untitled alert content',
    },
    {
        button: 'btn_not_closable',
        target: 'alert_not_closable',
        status: 'success',
        icon: 'fa-check',
        title: 'Not closable',
        closable: false,
        content: 'Not closable alert content',
    },
    {
        button: 'btn_width',
        target: 'alert_width',
        status: 'primary',
        icon: 'fa-info',
        title: 'Width 6',
        closable: true,
        content: 'Half-width alert content',
    },
    {
        button: 'btn_selector',
        target: 'alert_selector',
        status: 'warning',
        icon: 'fa-warning',
        title: 'By selector',
        closable: true,
        content: 'Selector alert content',
    },
];

// The cell next to the alert's name in the server values table
const serverValue = (page, alertId) => page.locator(`#alert_values td:text-is("${alertId}") + td`);

test.describe('alerts', () => {
    test.beforeEach(async ({ page }) => {
        await openApp(page, 'alerts');
    });

    for (const c of cases) {
        test(`${c.button} creates the expected alert`, async ({ page }) => {
            await page.click(`#${c.button}`);

            const alert = page.locator(`#${c.target} .alert`);
            await expect(alert).toHaveCount(1);
            await expect(alert).toHaveId(`${c.target}-alert`);
            await expect(alert).toHaveClass(new RegExp(`alert-${c.status}`));
            await expect(alert.locator('i.icon')).toHaveClass(new RegExp(c.icon));
            await expect(alert.locator('button.close')).toHaveCount(c.closable ? 1 : 0);
            await expect(alert).toContainText(c.content);

            if (c.title) {
                await expect(alert.locator('h5')).toHaveText(c.title);
            } else {
                await expect(alert.locator('h5')).toHaveCount(0);
            }
        });
    }

    test('danger alert has elevation 3', async ({ page }) => {
        await page.click('#btn_danger');
        await expect(page.locator('#alert_danger .alert')).toHaveClass(/elevation-3/);
    });

    test('width 6 wraps the alert in a half-width column', async ({ page }) => {
        await page.click('#btn_width');
        await expect(page.locator('#alert_width > .col-sm-6 > .alert')).toHaveCount(1);
    });

    test('server receives TRUE when an alert is shown and FALSE when it is closed', async ({ page }) => {
        await expect(serverValue(page, 'alert_primary')).toHaveText('not set');

        await page.click('#btn_primary');
        await expect(serverValue(page, 'alert_primary')).toHaveText('TRUE');

        await page.click('#alert_primary .alert button.close');
        await expect(page.locator('#alert_primary .alert')).toHaveCount(0);
        await expect(serverValue(page, 'alert_primary')).toHaveText('FALSE');
    });

    test('a second alert on the same id is not added, and the console warns', async ({ page }) => {
        const messages = collectConsole(page);

        await page.click('#btn_duplicate');
        await expect(page.locator('#alert_duplicate .alert')).toHaveCount(1);
        await page.click('#btn_duplicate');
        await expect.poll(() => messages.warnings).toContain('#alert_duplicate already has an alert!');
        await expect(page.locator('#alert_duplicate .alert')).toHaveCount(1);
    });

    test('an unknown status still creates the alert, and the console warns', async ({ page }) => {
        const messages = collectConsole(page);

        await page.click('#btn_unknown_status');
        await expect(page.locator('#alert_unknown_status .alert')).toHaveCount(1);
        await expect.poll(() => messages.warnings).toContain('unknown does not belong to allowed statuses!');
    });

    test('an unknown status gives no fa-undefined icon', async ({ page }) => {
        test.fail(true, 'Known bug: alerts with an unknown status get an icon with the class fa-undefined');

        await page.click('#btn_unknown_status');
        await expect(page.locator('#alert_unknown_status .alert')).toHaveCount(1);
        await expect(page.locator('#alert_unknown_status .alert i.fa-undefined')).toHaveCount(0, { timeout: 2000 });
    });

    test('closing an alert raises no page errors', async ({ page }) => {
        test.fail(true, 'Known bug: the close-button click handler throws a TypeError');
        const messages = collectConsole(page);

        await page.click('#btn_primary');
        await page.click('#alert_primary .alert button.close');
        await expect(page.locator('#alert_primary .alert')).toHaveCount(0);
        await page.waitForTimeout(500);

        expect(messages.pageErrors).toEqual([]);
    });

    test('server receives TRUE for an alert created with selector', async ({ page }) => {
        test.fail(true, 'Known bug: alerts created with selector set an input with an empty name');

        await page.click('#btn_selector');
        await expect(page.locator('#alert_selector .alert')).toHaveCount(1);
        await expect(serverValue(page, 'alert_selector')).toHaveText('TRUE', { timeout: 2000 });
    });

    test('a second alert created with selector is not added, and the console warns', async ({ page }) => {
        test.fail(true, 'Known bug: alerts created with selector skip the duplicate check');
        const messages = collectConsole(page);

        await page.click('#btn_selector');
        await expect(page.locator('#alert_selector .alert')).toHaveCount(1);
        await page.click('#btn_selector');
        await expect
            .poll(() => messages.warnings, { timeout: 2000 })
            .toContain('#alert_selector already has an alert!');
        await expect(page.locator('#alert_selector .alert')).toHaveCount(1);
    });
});
