// Test apps and the port each one runs on, shared by playwright.config.mjs and the tests.

export const apps = {
    busy_indicator: 8101,
    alerts: 8102,
    react_table_tooltips: 8103,
    layout_css: 8104,
    load_order: 8105,
};

export const appUrl = (app) => `http://127.0.0.1:${apps[app]}`;
