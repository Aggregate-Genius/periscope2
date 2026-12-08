// Test extension for the load_order test app. Loaded as an ES module, so it runs
// after the page is parsed, and after periscope2.js, which comes before it in the page.
// Records that it ran and the page's loading state at that moment.

window.loadOrderLog = window.loadOrderLog ?? [];
window.loadOrderLog.push({ name: 'ext.js', readyState: document.readyState });

// Fill in the Observed column of the table on the page, for checking by hand
const describe = (entry) =>
    `${entry.name}, ${entry.readyState === 'loading' ? 'while the page was still loading' : 'after the page had been parsed'}`;
const observedCells = document.querySelectorAll('#js_order td.observed');
window.loadOrderLog.forEach((entry, index) => {
    if (observedCells[index]) {
        observedCells[index].textContent = describe(entry);
    }
});
