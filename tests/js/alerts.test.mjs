// Unit tests for the 'pcreate-alert' message handler in periscope2.js, which shows the alerts that
// createPSAlert() sends.
// The end-to-end tests in tests/e2e/alerts/ cover the same feature in a running app.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { loadPeriscope2 } from './helpers.mjs';

describe("'pcreate-alert' message handler", () => {
    let shiny;

    beforeEach(async () => {
        document.body.innerHTML = '<div id="save_status"></div>';
        shiny = await loadPeriscope2();
    });

    afterEach(() => {
        vi.useRealTimers();
    });

    it('adds a closable alert with a title to the element with the id, and tells the server it is shown', () => {
        // The message that createPSAlert(id = "save_status", options = list(...)) sends
        shiny.receiveMessage('pcreate-alert', {
            id: 'save_status',
            options: {
                status: 'success',
                title: 'Saved',
                content: 'Your changes were saved.',
                closable: true,
            },
        });

        const alert = document.querySelector('#save_status > #save_status-alert');
        expect(alert).not.toBeNull();
        expect([...alert.classList]).toEqual(['alert', 'alert-dismissible', 'alert-success']);
        expect(alert.querySelector('button.close[data-dismiss="alert"]')).not.toBeNull();
        expect(alert.querySelector('h5').textContent).toBe('Saved');
        expect(alert.querySelector('h5 > i').className).toBe('icon fa fa-check');
        expect(alert.textContent).toContain('Your changes were saved.');

        expect(shiny.setInputValue).toHaveBeenCalledExactlyOnceWith('save_status', true, { priority: 'event' });
    });
});
