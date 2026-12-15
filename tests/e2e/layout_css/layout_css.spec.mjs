// Baseline tests for the page layout and the parts the package CSS styles.
//
// The @screenshot tests save screenshots to screenshots/current/ for comparison with
// the reference images in screenshots/reference/. They don't fail on differences:
// the comparison is a local review step, because fonts render differently on each OS.
// Run them with `npm run screenshots` (tests/e2e/screenshots.mjs), which empties
// screenshots/current/ first and writes screenshots/current/compare.html afterwards.
// `npm run test:e2e` skips them.

import path from 'node:path';
import { test, expect } from '@playwright/test';
import { openApp } from '../helpers.mjs';

const screenshotDir = path.join(import.meta.dirname, 'screenshots', 'current');

// Opens the layout_css app and waits until the plot and both tables have rendered.
async function openLayoutApp(page) {
    await openApp(page, 'layout_css');
    await expect(page.locator('#box_plot img')).toBeVisible();
    await expect(page.locator('#layout_react_table-reactTableOutputID .rt-tbody .rt-tr')).toHaveCount(4);
    await expect(page.locator('#box_dt_table .dataTables_wrapper tbody tr')).toHaveCount(4);
}

test.describe('layout and package CSS', () => {
    test.beforeEach(async ({ page }) => {
        await openLayoutApp(page);
    });

    test('shows every page part', async ({ page }) => {
        await expect(page.locator('div#app_header a#app_info')).toBeVisible();
        await expect(page.locator('div.periscope-busy-ind')).toBeHidden();
        await expect(page.locator('aside#sidebarId')).toBeVisible();
        await expect(page.locator('table.shiny-table')).toBeVisible();
        await expect(page.locator('#layout_reset-resetButton')).toBeAttached();
        await expect(page.locator('.periscope-download-btn')).toHaveCount(5);
    });

    test('header title opens the application info dialog', async ({ page }) => {
        await page.click('a#app_info');
        await expect(page.locator('h2#swal2-title')).toBeVisible();
        await expect(page.locator('div#swal2-html-container')).toHaveText(/Application info dialog/);
    });

    test('right sidebar opens', async ({ page }) => {
        await page.click('[data-widget="control-sidebar"]');
        await expect(page.locator('body')).toHaveClass(/control-sidebar-slide-open/);
        await expect(page.locator('aside#controlbarId')).toBeVisible();
    });

    test('multi-type download button opens its list of types', async ({ page }) => {
        const button = page.locator('#layout_download_multi-downloadFileList');
        await button.click();
        await expect(page.locator('#layout_download_multi-testList')).toBeVisible();
        await expect(page.locator('#layout_download_multi-testList .periscope-download-choice')).toHaveText([
            'csv',
            'tsv',
        ]);
    });
});

test.describe('layout screenshots @screenshot', () => {
    test.beforeEach(async ({ page }) => {
        await openLayoutApp(page);
        await page.evaluate(() => document.fonts.ready);
    });

    // Window-sized shots of the top and bottom of the page. A fullPage screenshot resizes the
    // window to the page height, and the layout reacts by moving the content under the sidebar.
    test('page', async ({ page }) => {
        await page.screenshot({ path: path.join(screenshotDir, 'page_top.png') });
        await page.mouse.wheel(0, 2000);
        await page.waitForTimeout(500);
        await page.screenshot({ path: path.join(screenshotDir, 'page_bottom.png') });
    });

    test('application info dialog', async ({ page }) => {
        await page.click('a#app_info');
        await expect(page.locator('h2#swal2-title')).toBeVisible();
        await page.waitForTimeout(1000); // let the slide-in animation finish
        await page.screenshot({ path: path.join(screenshotDir, 'app_info_dialog.png') });
    });

    test('right sidebar', async ({ page }) => {
        await page.click('[data-widget="control-sidebar"]');
        await expect(page.locator('aside#controlbarId')).toBeVisible();
        await page.waitForTimeout(1000); // let the slide-in animation finish
        await page.screenshot({ path: path.join(screenshotDir, 'right_sidebar.png') });
    });

    test('download button tooltip', async ({ page }) => {
        const trigger = page.locator('#layout_react_table-reactTableButtonDiv [data-toggle="tooltip"]');
        await trigger.hover();
        await expect(page.locator('.tooltip.show')).toBeVisible();
        await page.screenshot({ path: path.join(screenshotDir, 'download_tooltip.png') });
    });
});
