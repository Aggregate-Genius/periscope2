# End-to-end test apps

Small apps for end-to-end (e2e) tests: each shows one part of the package JavaScript and CSS.
They are the reference for how each feature should behave, for checking by hand and for the functional tests.

Each app folder holds only that app's own files: its `program/` files and, when it needs them,
its own `www/css/custom.css` and `www/js/custom.js`.
`launcher.R` builds a complete app each time:

1. loads the package source with `pkgload::load_all()`, so no reinstall is needed
2. creates a blank app with `create_application()` in a new temp folder,
   with a left or right sidebar when the test app has `ui_left_sidebar.R` or `ui_right_sidebar.R`
3. copies the test app's `program/` files over the generated ones
4. copies the test app's `www/css/custom.css` and `www/js/custom.js`, when it has them, over the generated stubs
5. sets the header title to the first line of the app's `title.txt`, or to the app name when there is no `title.txt`.
   An app that has its own `program/ui_header.R` keeps the title set there
6. runs the app

The package JavaScript and CSS reach the apps exactly as they reach any generated app,
so test apps' `www/` files hold only app code.
`www/css/custom.css` and `www/js/custom.js` are the only `www/` files a test app can have:
the launcher stops with an error on any other.

## Setup

Running the apps by hand needs only R with the package's dependencies, including the suggested packages and `pkgload`.
In R, from the package root:

```r
devtools::install_dev_deps()
```

The functional tests and the screenshots also need Node (the version in [`CONTRIBUTING.md`](../../CONTRIBUTING.md); CI uses Node 24)
and Playwright's Chromium.
Once, in a terminal in the package root:

```bash
npm ci                            # again after package.json changes
npx playwright install chromium
```

## Running an app

From the package root:

```bash
Rscript tests/e2e/launcher.R alerts 8102
```

Then open http://127.0.0.1:8102.
Or, in an R session started in the package root:

```r
source("tests/e2e/launcher.R")
run_test_app()      # lists the test apps
run_test_app("alerts")
```

Each app shows its instructions on the page.

## Apps

| App | Shows |
|---|---|
| `busy_indicator` | The header busy indicator: shown for a 2 second task, not shown for a 0.1 second task |
| `alerts` | `createPSAlert()`: each status, with and without a title, closable and not, `width`, `selector` in place of `id`, a duplicate alert, an unknown status, and the value the server receives when each alert is shown and closed |
| `react_table_tooltips` | Download button tooltips on `downloadableReactTable`: a table on page load, one with a single download type, one added after page load, and one added after page load where the app calls `initializeReactTableTooltips()` |
| `layout_css` | The page parts the package CSS styles: header, both sidebars, the app info dialog, download buttons, the table and plot modules, a shiny table and the app reset button. Fixed data and no announcement banner, so it looks the same on every run |
| `load_order` | The load order of periscope2's files, a test extension's files registered with `register_extension()`, and the app's own `www/css/custom.css` and `www/js/custom.js`: their order in `<head>`, which CSS rule wins, the order the scripts run in, and no console errors |

## Functional tests

Each app has Playwright tests in `<app>/<app>.spec.mjs`.

**When to run them:** before and after any change to the package JavaScript or CSS, or to the app templates,
and before opening a pull request with such changes.
CI also runs them.
For R-only changes, the testthat tests are enough.

**How to run them,** from the package root, after the [setup](#setup):

```bash
npm run test:e2e   # about 1.5 minutes
```

**Reading the results:** the summary line is what counts.
"N passed" with no failures means everything is as expected, including the tests for known bugs.
Those are expected to fail until the bug is fixed, so they show `✘` but still count as passed.
If a test fails, `npx playwright show-report` shows the failed step and a trace of the page.

Run only one Playwright run at a time in a checkout: runs share the app ports and `test-results/`, and break each other.

Playwright starts each app with `launcher.R` on the port listed in `apps.mjs`, or uses it if it is already running.
When `R_HOME` is set, as it is in an RStudio terminal, it runs `$R_HOME/bin/Rscript`,
so the apps use the same R and packages as the RStudio session
even when the `Rscript` on `PATH` is a different R install.
Otherwise it runs `Rscript` from `PATH`.
Tests run one at a time, because each app is a single R process.

Tests for known bugs check the correct behavior and are marked `test.fail()`, with a reason naming the bug.
Playwright shows them as `✘` and counts them as passed while the bug is there.
When a fix lands, the test passes, Playwright reports it as failing because it was expected to fail,
and the marker should be removed.

## Screenshots

Run after changes to how generated apps look, mainly CSS changes:

```bash
npm run screenshots
```

saves screenshots of `layout_css` at 1920×1080 to `layout_css/screenshots/current/` (not committed).
It empties that folder first, so only this run's screenshots are there.
It then writes `layout_css/screenshots/current/compare.html`,
which shows each new screenshot next to the reference image of the same name from `layout_css/screenshots/reference/`,
labelled "Current" and "Reference", in that order.
Open it in a browser and compare them by eye, or ask Claude to compare them.
Click an image to open it on its own in a new tab, as wide as the window, under "Current" and "Reference" tabs,
with the kind and file name in the browser tab title.
Switch between the two tabs, or press T, to see the current and reference image in the same place,
which makes small differences easier to see.
Previous and Next, or the left and right arrow keys, go to the next screenshot without going back to the overview,
staying on the same tab unless that image is missing.
A screenshot with no reference image, or a reference with no new screenshot, shows as missing.
Fonts render differently on each operating system, so this is a review step and not a pass/fail test.
When a change to the look is intended, copy the new `.png` files from `current/` into `reference/` (not `compare.html`).

## Adding an app

Create `tests/e2e/<name>/program/` with only the files that differ from the blank template,
usually `ui_body.R` and `server_local.R`,
and a one-line `tests/e2e/<name>/title.txt` with the app's header title.
An app that needs its own JavaScript or CSS puts it in `tests/e2e/<name>/www/js/custom.js`
or `tests/e2e/<name>/www/css/custom.css`, which replace the generated stubs.
Start each file with a comment naming the app, put the steps to check on the page,
and use fixed data so the app looks the same on every run.
Add the app and a free port to `apps.mjs`, and its tests in `<name>/<name>.spec.mjs`.
