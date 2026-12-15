// Runs before each test file, in the jsdom environment that vitest.config.mjs sets up.
// Adds the libraries that periscope2.js expects on the page, at the versions apps use:
// jQuery from shiny, and Bootstrap (with Popper) from bs4Dash.
// Keep the versions in package.json the same as the ones shiny and bs4Dash ship.
// Shiny itself is not loaded here: loadPeriscope2() in helpers.mjs adds a stand-in for it.

import { beforeAll } from 'vitest';
import jQuery from 'jquery';
import 'bootstrap/dist/js/bootstrap.bundle.js';

globalThis.$ = jQuery;
globalThis.jQuery = jQuery;

// Wait until jQuery has seen the page as ready, so that tests start from the state of a loaded page.
beforeAll(() => new Promise((resolve) => jQuery(resolve)));
