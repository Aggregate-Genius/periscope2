// App JavaScript for the load_order test app. A classic script, so it runs as soon
// as it is parsed, while the page is still loading, before periscope2.js and the
// extension's ext.js, which are modules.
// Records that it ran and the page's loading state at that moment.

window.loadOrderLog = window.loadOrderLog ?? [];
window.loadOrderLog.push({ name: 'custom.js', readyState: document.readyState });
