// Helpers for the unit tests of periscope2.js.

import { vi } from 'vitest';

// A stand-in for the Shiny object that an app's page has.
// It records the custom message handlers that periscope2.js registers and the input values it sets.
// receiveMessage() delivers a message to a handler, as session$sendCustomMessage() does in the app.
function createShinyStandIn() {
    const handlers = new Map();

    return {
        addCustomMessageHandler: vi.fn((type, handler) => {
            handlers.set(type, handler);
        }),
        setInputValue: vi.fn(),
        receiveMessage(type, message) {
            const handler = handlers.get(type);
            if (!handler) {
                throw new Error(`periscope2.js registered no handler for the '${type}' message`);
            }
            handler(message);
        },
    };
}

// Loads a fresh copy of periscope2.js, as an app's page does, and returns the Shiny stand-in it uses.
//
// Timers are faked before the file loads, so that the busy indicator's polling does not run on its own.
// Use vi.advanceTimersByTime() to move time on, which also runs the file's $(document).ready() code.
// Call vi.useRealTimers() after each test, in afterEach().
export async function loadPeriscope2() {
    const shiny = createShinyStandIn();
    globalThis.Shiny = shiny;

    vi.useFakeTimers();
    vi.resetModules();
    await import('../../inst/www/periscope2.js');

    return shiny;
}
