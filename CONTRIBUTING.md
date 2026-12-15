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
The Node version to use is in the setup section of [`tests/e2e/README.md`](tests/e2e/README.md).

**R.** In an R session started in the package root:

```r
devtools::install_dev_deps()
```

This installs the package's dependencies, including the suggested packages and `pkgload`.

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
| `devtools::check()` | The full `R CMD check`, as CI runs it. Run before opening a pull request |

The code standards (indentation, `pkg::fun()` calls, roxygen conventions, testing guidelines) are in [`AGENTS.md`](AGENTS.md).

If the spell check flags a new word in the documentation, add it to `inst/WORDLIST`.
`spelling::spell_check_package()` lists the words it flags.

## Working on the JavaScript and CSS

The package JavaScript and CSS are two files, `inst/www/periscope2.js` and `inst/www/periscope2.css`.
The JavaScript standards, including the supported browsers, are in [`AGENTS.md`](AGENTS.md).

### Linting and formatting

Run these from the package root in a shell, after `npm ci`:

| Command | What it does |
|---|---|
| `npm run lint` | Checks `periscope2.js` with ESLint and reports problems. It changes no files |
| `npm run format` | Reformats `periscope2.js` and `periscope2.css` with Prettier. **It rewrites the files** |
| `npm run format:check` | Reports the files Prettier would change, without changing them |

**Before committing a change to either file, run `npm run format`, then `npm run lint`.**
Formatting settings are in `.prettierrc.json` and lint rules are in `eslint.config.mjs`.
The linter enforces the ES2022 language level described in `AGENTS.md`.

The linter only checks `inst/www/periscope2.js`; it does not check the CSS.
`format` and `format:check` cover both files.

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

### Functional tests and screenshots

Run the Playwright tests before and after any change to `periscope2.js`, `periscope2.css` or the app templates in `inst/fw_templ/`,
and before opening a pull request with such a change.
For R-only changes, the unit tests are enough.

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
| R code | `devtools::document()` (if roxygen changed), `devtools::test()`, `devtools::check()` |
| `periscope2.js` | `npm run format`, `npm run lint`, `npm run test:unit`, `npm run test:e2e` |
| `periscope2.css` | `npm run format`, `npm run test:e2e`, `npm run screenshots` and review the comparison |
| App templates (`inst/fw_templ/`) | `devtools::test()`, `npm run test:e2e` |

For any user-visible change, also add an entry to `NEWS.md`,
under the development version at the top,
in the New Features, Enhancements or Bug Fixes group.

## Continuous integration

CI is CircleCI; see `.circleci/config.yml`.
It runs the linter and the unit and functional tests, but not `format:check`, so an unformatted file will not fail CI.
Run `npm run format` before you commit.

## Documentation files

- `man/` and `docs/` are generated.
  Change the roxygen comments or the vignettes, and regenerate.
- In the developer docs (`AGENTS.md`, this file, `tests/e2e/README.md` and new files like them),
  put each sentence on its own line, as described in `AGENTS.md`.
  `README.md`, `NEWS.md` and the vignettes keep one line per paragraph.
