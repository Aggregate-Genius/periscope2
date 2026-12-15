# Contributing to periscope2

This guide is for people who work on the periscope2 package itself.
If you want to build apps with periscope2, see the [README](README.md) and the package vignettes instead.

It covers how to set up a development environment and the checks to run before opening a pull request.
The code standards are in [`AGENTS.md`](AGENTS.md),
which also gives AI coding agents a short list of the same commands.
Everything about the end-to-end test apps is in [`tests/e2e/README.md`](tests/e2e/README.md).

## What is in the repository

periscope2 is an R package with a small amount of JavaScript and CSS, so there are two toolchains:
R (devtools, testthat, roxygen2) for the package, and Node (ESLint, Prettier, Vitest, Playwright) for the JavaScript and CSS.
The Node tooling is for development only.
It is not part of the R package, and `.Rbuildignore` keeps it out of the built package.
The "Repository layout" section of [`AGENTS.md`](AGENTS.md) says where things live.

## Setting up

You need R (4.2 or later) and, for the JavaScript and CSS tooling, Node.
Use Node 24 (24.18 or later), the version CI uses.
Node 22.23 or later also works.
Not all the tools support odd-numbered Node releases, such as 23 and 25.

**R.** In an R session started in the package root:

```r
install.packages("devtools")
devtools::install_dev_deps()
```

This installs the package's dependencies, including the suggested packages.
`pkgload`, which the test apps use, comes with devtools.

**Node.** Once, in a terminal in the package root:

```bash
npm ci
npx playwright install chromium
```

Run `npm ci` again whenever `package.json` or `package-lock.json` changes, for example after pulling a branch that changed them.
`npm ci` installs exactly the versions in `package-lock.json`, so everyone, and CI, gets the same tool versions.
The Playwright step downloads the browser that the functional tests use.
You can skip the Node setup if you only change R code.

## Working on R code

Run these from the package root in R:

| Command | When |
|---|---|
| `devtools::load_all()` | Load the package source while you work, with no reinstall |
| `devtools::document()` | After changing roxygen comments. Regenerates `man/` and `NAMESPACE` |
| `devtools::test()` | Run the unit tests. `devtools::test(filter = "downloadable_react_table")` runs one test file |
| `devtools::check()` | The full `R CMD check`, which CI also runs. Run before opening a pull request |

The code standards (indentation, `pkg::fun()` calls, roxygen conventions, testing guidelines) are in [`AGENTS.md`](AGENTS.md).

If the spell check flags a new word in the documentation, add it to `inst/WORDLIST`.
`spelling::spell_check_package()` lists the words it flags.

## Working on the JavaScript and CSS

The package JavaScript and CSS are two files, `inst/www/periscope2.js` and `inst/www/periscope2.css`.
The JavaScript standards, including the supported browsers, are in [`AGENTS.md`](AGENTS.md).

### Linting and formatting

The linter and the formatter cover all the JavaScript and CSS in the package, not only those two files:
the app templates in `inst/fw_templ/`, the tests and test apps in `tests/`, `vignettes/style.css`
and the `*.mjs` configs in the package root.
Generated files in `docs/` are not checked.
If you add JavaScript or CSS somewhere not listed here,
add it to the `lint` and `format` scripts in `package.json` and to the matching block in `eslint.config.mjs`.
ESLint reports no problems for a file that no block in `eslint.config.mjs` matches, so a missing pattern is easy to miss.

Run these from the package root in a shell, after `npm ci`:

| Command | What it does |
|---|---|
| `npm run lint` | Checks the JavaScript with ESLint and reports problems. It changes no files |
| `npm run format` | Reformats the JavaScript and CSS with Prettier. **It rewrites the files** |
| `npm run format:check` | Reports the files Prettier would change, without changing them |

**Before committing a change to any JavaScript or CSS file, run `npm run format`, then `npm run lint`.**
Formatting settings are in `.prettierrc.json` and lint rules are in `eslint.config.mjs`.

The linter treats two kinds of JavaScript differently:

- Browser code, which runs in the user's browser: `periscope2.js`, the templates' `custom.js`
  and the test apps' `*.js` files in `tests/e2e/`.
  The linter enforces the ES2022 language level described in `AGENTS.md`.
- Node code: the `*.mjs` configs and the tests.
  They run in Node, so the ES2022 limit does not apply.

`periscope2.js` and the sample app's `custom.js` have not been modernized yet,
so a few of the style rules are off for them until they are.

If the linter reports a problem, fix the code.
Do not silence the rule with a comment or a config change unless the team has agreed to it.

### Unit tests

The unit tests of `periscope2.js` use Vitest and are in `tests/js/`, one `<name>.test.mjs` file per part of the code.
They need Node only, not R.

```bash
npm run test:unit
```

`npx vitest` runs them in watch mode, which reruns the tests when a file changes.
`npx vitest run tests/js/<name>.test.mjs` runs one file.
The settings are in `vitest.config.mjs`.

The tests run in a simulated browser (jsdom) that is set up like an app's page:

- `tests/js/setup.mjs` adds jQuery and Bootstrap (with Popper) before each test file.
  Their versions in `package.json` match the ones apps get from shiny and bs4Dash.
  When a new version of shiny or bs4Dash changes them, change them in `package.json` too.
- `loadPeriscope2()` in `tests/js/helpers.mjs` loads a fresh copy of `periscope2.js`
  and returns a stand-in for the `Shiny` object.
  `receiveMessage(type, message)` delivers a custom message as the server would,
  and `setInputValue` records the input values that `periscope2.js` sets, for checking with `expect()`.
- Timers are faked, so the busy indicator's polling and the `$(document).ready()` code run
  only when a test moves time on with `vi.advanceTimersByTime()`.
  Call `vi.useRealTimers()` in `afterEach()`.

`tests/js/alerts.test.mjs` is an example to start from.
A test for a known bug checks the correct behavior and is marked `it.fails`, as described in `AGENTS.md`.

### Functional tests and screenshots

Run the Playwright tests before and after any change to `periscope2.js`, `periscope2.css` or the app templates in `inst/fw_templ/`,
and before opening a pull request with such a change.
Also run them after a change to R code behind a feature that has a test app in `tests/e2e/`,
such as `createPSAlert()`, `downloadableReactTable` or the way `create_application()` builds an app.
For other R changes, the unit tests are enough.

```bash
npm run test:e2e
```

After a change that affects how generated apps look, mainly CSS changes, also run `npm run screenshots`
and compare the new screenshots with the references by eye.

How to read the results, run a test app by hand, review screenshots and add a new test app
are all in [`tests/e2e/README.md`](tests/e2e/README.md).

## Before opening a pull request

| If you changed | Run |
|---|---|
| R code | `devtools::document()` (if roxygen changed), `devtools::test()`, `devtools::check()`, and `npm run test:e2e` if a test app covers the feature |
| `periscope2.js` | `npm run format`, `npm run lint`, `npm run test:unit`, `npm run test:e2e` |
| Unit tests (`tests/js/`) | `npm run format`, `npm run lint`, `npm run test:unit` |
| `periscope2.css` | `npm run format`, `npm run test:e2e`, `npm run screenshots` and review the comparison |
| App templates (`inst/fw_templ/`) | `npm run format`, `npm run lint`, `devtools::test()`, `npm run test:e2e` |
| Any other JavaScript or CSS | `npm run format`, `npm run lint` (for JavaScript) |

For any user-visible change, also add an entry to `NEWS.md`,
under the development version at the top,
in the New Features, Enhancements or Bug Fixes group.

## Continuous integration

CI is CircleCI; see `.circleci/config.yml`.
It runs these jobs on every push:

| Job | What it runs |
|---|---|
| `Build-for-r4_2_0` | `R CMD check` on R 4.2 |
| `Build-for-rLATEST` | `R CMD check` and test coverage on the latest R |
| `Playwright-tests` | `npm run test:e2e` on the latest R, with Node and Chromium |
| `JavaScript-lint` | `npm run lint` and `npm run format:check` |
| `JavaScript-unit-tests` | `npm run test:unit` |

An unformatted JavaScript or CSS file fails the `JavaScript-lint` job, so run `npm run format` before you commit.

## Documentation files

- `man/` and `docs/` are generated.
  Change the roxygen comments or the vignettes, and regenerate.
- In the developer docs (`AGENTS.md`, this file, `tests/e2e/README.md` and new files like them),
  put each sentence on its own line, as described in `AGENTS.md`.
  `README.md`, `NEWS.md` and the vignettes keep one line per paragraph.
