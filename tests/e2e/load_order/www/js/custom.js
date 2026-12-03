// App JavaScript for the load_order test app. A classic script, so it runs as soon
// as it is parsed, before periscope2.js and the extension's ext.js, which are modules.
// Records that it ran and whether periscope2.js had run by then: periscope2.js
// defines window.initializeReactTableTooltips.

window.loadOrderLog = window.loadOrderLog ?? [];
window.loadOrderLog.push({
    name: 'custom.js',
    periscope2Ran: typeof window.initializeReactTableTooltips === 'function',
});
