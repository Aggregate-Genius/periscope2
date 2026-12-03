// Test extension for the load_order test app. Loaded as an ES module, so it runs
// after the page is parsed and after periscope2.js, which comes before it in the page.
// Records that it ran and whether periscope2.js had run by then: periscope2.js
// defines window.initializeReactTableTooltips.

window.loadOrderLog = window.loadOrderLog ?? [];
window.loadOrderLog.push({
    name: 'extension',
    periscope2Ran: typeof window.initializeReactTableTooltips === 'function',
});

// Show the order on the page, for checking by hand
const jsOrder = document.getElementById('js_order');
if (jsOrder) {
    jsOrder.textContent = window.loadOrderLog
        .map((entry) => `${entry.name} (${entry.periscope2Ran ? 'after' : 'before'} periscope2.js)`)
        .join(', then ');
}
