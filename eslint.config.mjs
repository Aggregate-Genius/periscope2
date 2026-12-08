// ESLint configuration for the package JavaScript in inst/www/.
// Run with `npm run lint`.

import js from '@eslint/js';
import esX from 'eslint-plugin-es-x';
import globals from 'globals';

export default [
    {
        files: ['inst/www/**/*.js'],
        ...js.configs.recommended,
    },
    // ES2022 is the maximum language level, for syntax and for built-in methods.
    // The es-x configs flag anything newer.
    {
        files: ['inst/www/**/*.js'],
        ...esX.configs['flat/restrict-to-es2022'],
    },
    {
        files: ['inst/www/**/*.js'],
        ...esX.configs['flat/restrict-to-es2022-intl-api'],
    },
    {
        files: ['inst/www/**/*.js'],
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
            'prefer-template': 'error',
            // Rules that the current code fails, to turn on with the JavaScript modernization:
            // 'no-var': 'error',
            // 'prefer-const': 'error',
            // 'prefer-arrow-callback': 'error',
            // 'eqeqeq': 'error',
        },
    },
];
