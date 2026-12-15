// Baseline tests for download button tooltips on downloadableReactTable.
// Tests marked test.fail() check the correct behavior of a known bug, named in the marker's reason.
// They pass while the bug is there. Remove the marker when the bug is fixed.

import { test, expect } from '@playwright/test';
import { openApp } from '../helpers.mjs';

// The Bootstrap tooltip popup, as opposed to the browser's plain title tooltip,
// which is not part of the page.
const bootstrapTooltip = (page) => page.locator('.tooltip.show');

// Hovers over a table's download button and returns the Bootstrap tooltip locator.
async function hoverDownloadButton(page, tableId) {
    const trigger = page.locator(`#${tableId}-reactTableButtonDiv [data-toggle="tooltip"]`);
    await expect(trigger).toBeVisible();
    await trigger.hover();
    return bootstrapTooltip(page);
}

// Moves the mouse off the download buttons and waits until the Bootstrap tooltip is gone.
async function moveAway(page) {
    await page.mouse.move(0, 0);
    await expect(bootstrapTooltip(page)).toHaveCount(0);
}

const styled = { name: 'data-tooltip-for', value: 'react-download-button' };

test.describe('react table download button tooltips', () => {
    test.beforeEach(async ({ page }) => {
        await openApp(page, 'react_table_tooltips');
    });

    test('A: table on page load shows a Bootstrap tooltip', async ({ page }) => {
        const tooltip = await hoverDownloadButton(page, 'table_initial');
        await expect(tooltip).toHaveText('Download table A');
    });

    test('A: popup is styled on the first and later hovers', async ({ page }) => {
        let tooltip = await hoverDownloadButton(page, 'table_initial');
        await expect(tooltip).toHaveAttribute(styled.name, styled.value);
        await moveAway(page);
        tooltip = await hoverDownloadButton(page, 'table_initial');
        await expect(tooltip).toHaveAttribute(styled.name, styled.value);
    });

    test('B: table with one download type shows a Bootstrap tooltip', async ({ page }) => {
        test.fail(true, 'Known bug: tables with a single download type get no Bootstrap tooltip');
        const tooltip = await hoverDownloadButton(page, 'table_single');
        await expect(tooltip).toHaveText('Download table B', { timeout: 2000 });
    });

    test('C: table added after page load shows a Bootstrap tooltip', async ({ page }) => {
        test.fail(true, 'Known bug: tables added after page load get no Bootstrap tooltip');
        await page.click('#add_later');
        const tooltip = await hoverDownloadButton(page, 'table_later');
        await expect(tooltip).toHaveText('Download table C', { timeout: 2000 });
    });

    test('D: table added after page load shows a Bootstrap tooltip when the app calls initializeReactTableTooltips()', async ({
        page,
    }) => {
        await page.click('#add_later_init');
        const tooltip = await hoverDownloadButton(page, 'table_later_init');
        await expect(tooltip).toHaveText('Download table D');
    });

    test('D: calling initializeReactTableTooltips() also sets up tables added earlier', async ({ page }) => {
        await page.click('#add_later');
        await expect(page.locator('#table_later-reactTableButtonDiv [data-toggle="tooltip"]')).toBeVisible();
        await page.click('#add_later_init');
        await expect(page.locator('#table_later_init-reactTableButtonDiv [data-toggle="tooltip"]')).toBeVisible();
        const tooltip = await hoverDownloadButton(page, 'table_later');
        await expect(tooltip).toHaveText('Download table C');
    });

    test('initializeReactTableTooltips() is available as a global function', async ({ page }) => {
        expect(await page.evaluate(() => typeof window.initializeReactTableTooltips)).toBe('function');
    });
});
