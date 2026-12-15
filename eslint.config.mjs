// ESLint configuration for all the JavaScript in the package. Run with `npm run lint`.
//
// There are two kinds of JavaScript, with different rules:
// - Browser code: the package JavaScript (inst/www/), the app templates (inst/fw_templ/)
//   and the test apps' own JavaScript (tests/e2e/**/*.js). It runs in the user's browser,
//   so it is limited to ES2022.
// - Node code: the tooling configs (*.mjs in the package root) and the tests (tests/**/*.mjs).
//   It runs in Node, so the ES2022 limit does not apply.

import js from '@eslint/js';
import esX from 'eslint-plugin-es-x';
import globals from 'globals';

const browserFiles = ['inst/**/*.js', 'tests/e2e/**/*.js'];
const nodeFiles = ['*.mjs', 'tests/**/*.mjs'];

// The rules from the JavaScript standards in AGENTS.md that ESLint can check.
const modernRules = {
    'prefer-template': 'error',
    'no-var': 'error',
    'prefer-const': 'error',
    'prefer-arrow-callback': 'error',
    eqeqeq: 'error',
};

export default [
    {
        files: [...browserFiles, ...nodeFiles],
        ...js.configs.recommended,
    },

    // Browser code
    // ES2022 is the maximum language level, for syntax and for built-in methods.
    // The es-x configs flag anything newer.
    {
        files: browserFiles,
        ...esX.configs['flat/restrict-to-es2022'],
    },
    {
        files: browserFiles,
        ...esX.configs['flat/restrict-to-es2022-intl-api'],
    },
    {
        files: browserFiles,
        languageOptions: {
            ecmaVersion: 2022,
            sourceType: 'module',
            globals: {
                ...globals.browser,
                $: 'readonly',
                jQuery: 'readonly',
                Shiny: 'readonly',
            },
        },
        settings: {
            // Without type information, es-x can't tell whether `x.findLast()` is Array.prototype.findLast (ES2023).
            // `aggressive` flags every call to a method name that is newer than ES2022.
            'es-x': { aggressive: true },
        },
        rules: {
            ...modernRules,
            // In aggressive mode these flag every call to forEach, map, filter, ... whose receiver is not
            // known to be an array, such as a NodeList or a jQuery object, as ES2025 iterator helpers.
            // Turned off because the same names are common ES5 array methods.
            // The iterator helpers with names that are not array methods (drop, take, toArray) are still flagged.
            'es-x/no-iterator-prototype-every': 'off',
            'es-x/no-iterator-prototype-filter': 'off',
            'es-x/no-iterator-prototype-find': 'off',
            'es-x/no-iterator-prototype-flatmap': 'off',
            'es-x/no-iterator-prototype-foreach': 'off',
            'es-x/no-iterator-prototype-map': 'off',
            'es-x/no-iterator-prototype-reduce': 'off',
            'es-x/no-iterator-prototype-some': 'off',
        },
    },
    // An app's custom.js is a classic script, not a module.
    {
        files: ['**/custom.js'],
        languageOptions: {
            sourceType: 'script',
        },
    },
    // Code that has not been migrated yet, as described in AGENTS.md.
    // Rules that it fails, to turn on with the JavaScript modernization.
    {
        files: ['inst/www/periscope2.js', 'inst/fw_templ/p_example/custom.js'],
        rules: {
            'no-var': 'off',
            'prefer-arrow-callback': 'off',
            eqeqeq: 'off',
        },
    },

    // Node code
    {
        files: nodeFiles,
        languageOptions: {
            ecmaVersion: 'latest',
            sourceType: 'module',
            globals: {
                ...globals.node,
            },
        },
        rules: modernRules,
    },
    // Tests that also use the browser's globals: the Vitest unit tests run in a simulated browser (jsdom),
    // and the Playwright tests pass functions to page.evaluate(), which run in the browser.
    {
        files: ['tests/js/**/*.mjs', 'tests/e2e/**/*.mjs'],
        languageOptions: {
            globals: {
                ...globals.browser,
                $: 'readonly',
                jQuery: 'readonly',
                Shiny: 'readonly',
            },
        },
    },
];
