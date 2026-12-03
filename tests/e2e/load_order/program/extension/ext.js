// Test extension for the load_order test app. Loaded as an ES module, so it runs
// after the page is parsed and after periscope2.js, which comes before it in the page.
// Records that it ran and whether periscope2.js had run by then: periscope2.js
// defines window.initializeReactTableTooltips.

window.loadOrderLog = window.loadOrderLog ?? [];
window.loadOrderLog.push({
    name: 'ext.js',
    periscope2Ran: typeof window.initializeReactTableTooltips === 'function',
});

// Show the order the scripts ran in on the page, for checking by hand. periscope2.js
// records nothing itself, so it goes in the list before the first script that saw
// that it had run.
const jsOrder = document.getElementById('js_order');
if (jsOrder) {
    const order = [];
    for (const entry of window.loadOrderLog) {
        if (entry.periscope2Ran && !order.includes('periscope2.js')) {
            order.push('periscope2.js');
        }
        order.push(entry.name);
    }
    if (!order.includes('periscope2.js')) {
        order.push('periscope2.js had not run');
    }
    jsOrder.textContent = order.join(', then ');
}
