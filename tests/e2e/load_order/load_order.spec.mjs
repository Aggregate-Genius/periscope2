// Tests for the load order of periscope2's files, a registered extension's files
// and the app's own www/css/custom.css and www/js/custom.js.

import { test, expect } from '@playwright/test';
import { openApp, collectConsole } from '../helpers.mjs';

// The stylesheets and scripts in <head>, in document order, as
// { tag, url, type }, where url is the href or src attribute as written.
const headFiles = (page) =>
    page.evaluate(() =>
        [...document.head.querySelectorAll('link[rel="stylesheet"], script[src]')].map((element) => ({
            tag: element.tagName.toLowerCase(),
            url: element.getAttribute(element.tagName === 'LINK' ? 'href' : 'src'),
            type: element.getAttribute('type'),
        })),
    );

// Index of the one file in the list whose url matches the pattern. Fails when
// there isn't exactly one, so a missing or duplicated file shows up clearly.
function indexOf(files, pattern) {
    const matches = files.map((file, index) => (pattern.test(file.url) ? index : -1)).filter((index) => index >= 0);
    expect(matches, `files matching ${pattern}`).toHaveLength(1);
    return matches[0];
}

test.describe('load order', () => {
    test('head lists periscope2 files, then the extension files, then the app files', async ({ page }) => {
        await openApp(page, 'load_order');
        const files = await headFiles(page);

        const periscope2Css = indexOf(files, /^periscope2-[^/]+\/periscope2\.css$/);
        const extensionCss = indexOf(files, /^load_order_test_ext-1\.0\.0\/ext\.css$/);
        const appCss = indexOf(files, /^css\/custom\.css$/);
        expect(periscope2Css).toBeLessThan(extensionCss);
        expect(extensionCss).toBeLessThan(appCss);

        const periscope2Js = indexOf(files, /^periscope2-[^/]+\/periscope2\.js$/);
        const extensionJs = indexOf(files, /^load_order_test_ext-1\.0\.0\/ext\.js$/);
        expect(periscope2Js).toBeLessThan(extensionJs);
        expect(files[periscope2Js].type).toBe('module');
        expect(files[extensionJs].type).toBe('module');
    });

    test('app CSS overrides extension CSS, which overrides periscope2 CSS', async ({ page }) => {
        await openApp(page, 'load_order');
        const probe = page.locator('#css_probe');

        // Set only by periscope2.css
        await expect(probe).toHaveCSS('padding-left', '12px');
        // periscope2.css 15px, overridden by ext.css
        await expect(probe).toHaveCSS('padding-right', '25px');
        // periscope2.css 12px, ext.css 20px, overridden by the app's custom.css
        await expect(probe).toHaveCSS('padding-top', '30px');
    });

    test('app custom.js runs while the page loads, and the extension after the page is parsed', async ({ page }) => {
        await openApp(page, 'load_order');

        expect(await page.evaluate(() => window.loadOrderLog)).toEqual([
            { name: 'custom.js', readyState: 'loading' },
            { name: 'ext.js', readyState: 'interactive' },
        ]);
        await expect(page.locator('#js_order td.observed')).toHaveText([
            'custom.js, while the page was still loading',
            'ext.js, after the page had been parsed',
        ]);
    });

    test('periscope2.js runs after app custom.js and before the extension', async ({ page }) => {
        // periscope2.js exposes nothing, so for this test only, add a line to the end of
        // the file as it is served that records when it runs, as custom.js and ext.js do.
        await page.route(/\/periscope2\.js$/, async (route) => {
            const response = await route.fetch();
            const body = `${await response.text()}
window.loadOrderLog?.push({ name: 'periscope2.js', readyState: document.readyState });
`;
            await route.fulfill({ response, body });
        });
        await openApp(page, 'load_order');

        expect(await page.evaluate(() => window.loadOrderLog)).toEqual([
            { name: 'custom.js', readyState: 'loading' },
            { name: 'periscope2.js', readyState: 'interactive' },
            { name: 'ext.js', readyState: 'interactive' },
        ]);
    });

    test('logs no console errors', async ({ page }) => {
        const messages = collectConsole(page);
        await openApp(page, 'load_order');

        expect(messages.pageErrors).toEqual([]);
        expect(messages.errors).toEqual([]);
    });
});
