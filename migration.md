# JavaScript/CSS migration: working notes

Temporary working notes for the periscope2 0.5.0 JavaScript and CSS work.
Records decisions as they are made and the questions still open.
Remove this file when the work is finished.

## Goals

1. **Restructure:** move the package JavaScript and CSS out of generated apps' `custom.js` and `custom.css`
   into package files loaded automatically.
2. **Migration support:** a startup check and an upgrade guide for existing apps.
3. **Tests and modernization:** add JavaScript tooling, fix the known bugs,
   then modernize the JavaScript to ES2022.

All three are released together in 0.5.0.

## Decided

### Process

- The team works with Claude Code and opencode.
  Both read AGENTS.md (Claude Code through CLAUDE.md), so no other tool-specific setup goes in the repo.
- This file is committed on the work branches so the team and their agents share it.
  It is excluded from the R package build and deleted before 0.5.0 is released.
- Each step is its own pull request into `can-dev-modernization`.
- Tests and modernization are done in this order:
  1. tooling (ESLint, Prettier and the CircleCI job that runs them)
  2. the bug fixes, each its own task and pull request (see Bugs to fix)
  3. modernization of the code the bug fixes have not already changed
- The `tests/e2e/` test apps and a Playwright baseline on the current JavaScript come first, before the restructure,
  so they can show the restructure did not change behavior.

### Restructure

- Package code moves to `inst/www/periscope2.js` and `inst/www/periscope2.css`.
- They are loaded as one `htmltools::htmlDependency`, attached in `create_application_dashboard()`,
  so existing apps need no `ui.R` change.
- `periscope2.js` is an ES module, so it runs after the app's `custom.js`.
  It exposes nothing globally: there is no `window.periscope2` object,
  because once `initializeReactTableTooltips()` is a no-op no package function needs to be public.
  The deprecated `initializeReactTableTooltips()` global is the only exception, until 0.6.0.
- Package CSS loads before the app's CSS, so apps can override it.
- Extension packages register their own JavaScript and CSS with `register_extension()`.
  Their CSS loads after periscope2's CSS and before the app's `custom.css`.
  Their JavaScript, as a module, runs after periscope2's JavaScript.
  Nothing in periscope2 names a particular extension.
- `initializeReactTableTooltips()` stays as a deprecated global in 0.5.0 and is removed in 0.6.0.
  Until the tooltip fix lands (see Tests and modernization), it keeps running the current setup.
- The template `custom.js` and `custom.css` for generated apps become short stubs for the app's own code.
  Each stub is a comment only, saying the file is for the app's own code.
  The sample app keeps its own code in its files.

### Migration support

- A startup check detects the old package section in `custom.js`/`custom.css`,
  and uses of the global `initializeReactTableTooltips()`,
  and shows a one-time R console warning pointing to the upgrade guide.
- The upgrade guide tells users to delete their calls to `initializeReactTableTooltips()`,
  since the function is no longer needed:
  periscope2 now sets up download button tooltips automatically, including on tables added after the page loads,
  which is the case apps called it for.
  Calls left in place fail once it is removed in 0.6.0.
- An upgrade guide, with instructions an AI agent can follow, replaces the planned `upgrade_application()` function.
  It is a new vignette, `migrate_to_v0_5_0`, like the existing `migrate_to_v0_2_0`.
- The startup check finds old code by its start and end markers only.
  There is no table of known versions, because nothing deletes sections automatically.
- Extension packages register the start and end markers of the blocks their earlier versions put in apps' files
  through `register_extension()`, inside or outside the periscope2 section, so the check covers their apps too.

### Tests and modernization

- Tooling: ESLint, with browser code pinned to ES2022 by `eslint-plugin-es-x`, and Prettier.
  Both cover all the JavaScript and CSS in the package, not only `periscope2.js` and `periscope2.css`.
- CSS is formatted with Prettier only.
  No CSS linter, and no CSS rule changes.
- Tests: Playwright against running Shiny apps, the `tests/e2e/` apps.
  There are no JavaScript unit tests (see Decision log).
- Tests lock in only behavior that will stay the same.
  Behavior being changed or fixed is tested against the new behavior.
- Bugs are fixed in their own pull requests, before modernization (see Bugs to fix).
- Modernize in small steps, re-running the linter and the Playwright tests after each.
  jQuery stays.
- The busy indicator's polling is replaced with Shiny's busy and idle events, in the busy indicator's bug fix.
- Download button tooltips are set up once on the page body with Bootstrap's `selector` option,
  so tables added after the page loads (for example through `renderUI`) get tooltips without any app code.
  This also fixes react tables with a single download type getting no tooltip.
  The popup is tagged with `data-tooltip-for` on `inserted.bs.tooltip`, not `show.bs.tooltip`,
  so it is styled however the tooltip is opened.
- With that fix, `initializeReactTableTooltips()` does nothing except log, once per page, a console warning:
  "periscope2: initializeReactTableTooltips() is deprecated and no longer needed.
  Download button tooltips are now set up automatically, including for tables added after the page loads.
  Remove this call.
  The function will be removed in periscope2 0.6.0."
- The tooltip fix is a behavior change, so it lands in its own bug fix with its tests, not in the restructure.
- The bug fixes write the code they change in ES2022.
  Modernization covers the rest, mainly the alert handler.
- The tooltip fix covers only `downloadableReactTable` download buttons.
  `downloadableTable` and `downloadablePlot` download buttons keep the browser's plain tooltip, as today.
- The README states the minimum browsers: Chrome/Edge 94, Firefox 93 and Safari 16.4,
  the first versions that support all of ES2022 (from MDN's compatibility data).
- Node tooling (`package.json`, ESLint, Prettier and Playwright configs) lives at the repo root.
  Each file is excluded from the R package build, and `node_modules/` is git-ignored.
- CI: separate CircleCI jobs run the linter and the Playwright tests, alongside the existing R jobs.
  The `Playwright-tests` job is added with the test apps: it runs on `rocker/verse:latest`,
  installs Node 24, the R packages the apps need and Chromium, then runs `npm run test:e2e`.
  The `JavaScript-lint` job comes with the tooling: it runs ESLint and Prettier's format check.
- Playwright in CI checks page content and behavior only.
  Screenshot comparison against reference images is a local, Claude-assisted review step,
  because fonts render differently on Mac and Linux.
- Small test apps for end-to-end tests and manual checks live in `tests/e2e/`,
  and AGENTS.md points to them as the reference for each feature.
- The test apps run against the package source (`pkgload::load_all()`), not the installed periscope2,
  so there is no reinstall before a run.
- Playwright (`@playwright/test` 1.65.1, pinned) runs the test app tests with Chromium at 1920×1080,
  one test at a time.
  `npm run test:e2e` runs the tests, `npm run screenshots` saves the `layout_css` screenshots.
  Reference screenshots are committed in `tests/e2e/layout_css/screenshots/reference/`.

## Bugs to fix

Found by reading the current package JavaScript.
Bugs marked **(confirmed)** were seen in a browser with the `tests/e2e/` apps.
The others are removed by the fix for a confirmed bug, or are checked by the steps to reproduce when they are fixed.
Each fix is its own pull request, with its own NEWS.md entry under Bug Fixes.
It is tested by hand with the bug's steps to reproduce,
and removes the `test.fail()` marker from each Playwright test that the fix makes pass.
A bug that has no Playwright test gets one with its fix.

### When each bug is fixed

- **Test apps and Playwright baseline:** no fixes.
  Tests of known-broken behavior are written for the correct behavior
  and marked as expected failures (`test.fail()`), or left out, so a later fix doesn't show up as a test failure.
- **Restructure (Task 1):** only the undeclared `busyTimeout` and `title`, because strict mode turns them into errors.
- **Tooling:** no fixes.
  The bug fixes start after it is merged,
  because Prettier's first run reformats the whole of `periscope2.js` and would conflict with every fix.
- **Bug fixes, after the tooling and before modernization:** one task and pull request per bug.
  - Alerts: the close button fix first, then the `selector` fix, because both change the same lines.
    The unknown status fix changes other lines and can run alongside them.
  - Download button tooltips: the fix for tables added after the page loads also fixes tables with one download type,
    because the new selector matches both.
    Do it first.
    The single-type bug's task then only checks that bug is gone.
  - Busy indicator: the three remaining bugs are fixed together,
    by replacing the polling with Shiny's busy and idle events.
    Independent of the other fixes.
- **Modernization:** no fixes.
  Behavior does not change.

### Busy indicator

The first is fixed in the restructure, because strict mode requires it.
The other three are fixed together in one bug fix, by replacing the polling with Shiny's busy and idle events.

- `busyTimeout` is never declared, so it becomes a global.
  This is an error in strict mode, which applies once the file is a module.
- While Shiny is busy, every 100ms poll starts a new 250ms timer and overwrites `busyTimeout`,
  so only the last timer is ever cleared.
- The busy check compares the whole `class` attribute of `<html>` to `'shiny-busy'`,
  so it fails if any other class is on `<html>`. **(confirmed)**
  In the `busy_indicator` test app, adding a class to `<html>` stops the indicator from showing.
- The indicator is set to `display: inline-flex` before `fadeIn(500)`, so the fade never shows. **(confirmed)**
  We don't need the fade: remove the `fadeIn(500)` call and show the indicator straight away.

### Alerts (`pcreate-alert` handler)

- `title` is never declared, so it becomes a global.
  Same strict-mode error as `busyTimeout`.
- The close-button click handler calls `$(this).parent.attr('id')` (missing `()`),
  which throws a `TypeError` on every click.
  **(confirmed)**
- The same handler uses the selector `` `#${alertId}.` ``, which has a stray trailing `.` and is invalid.
- Each new alert binds another click handler to every close button on the page,
  so older alerts collect duplicate handlers.
- That click handler may be unneeded: Bootstrap 4 fires `closed.bs.alert` itself
  when an alert is dismissed. **(confirmed)**
  In the `alerts` test app, closing an alert still sends `FALSE` to the server even though the handler throws,
  so Bootstrap's own event is enough.
  Remove the handler, and the three bugs above with it.
- Alerts created with `selector` in place of `id` don't work properly,
  because three steps still use `message.id`, which is undefined then:
  - the duplicate check never finds an existing alert, so duplicates are allowed
  - `Shiny.setInputValue()` gets an undefined input name,
    so Shiny logs "Can't set input with empty name" and the server never gets a value **(confirmed)**
  - closing the alert never reaches the server
- An unknown or missing `status` leaves the icon class as `fa-undefined`.
  Minor.
  **(confirmed)**

### Download button tooltips (`downloadableReactTable`)

Both are fixed by the tooltip change under Tests and modernization.

- Tables added after the page loads (for example through `renderUI`) get no Bootstrap tooltip
  unless the app calls `initializeReactTableTooltips()` again. **(confirmed)**
  Users see only the browser's plain tooltip.
  Calling it sets up every table on the page,
  so in the `react_table_tooltips` app, table C's Bootstrap tooltip starts working once table D is added.
- Tables with a single download type get no Bootstrap tooltip at all.
  **(confirmed)**

Not a bug: an earlier note said the first popup is unstyled,
because the handler that tags it runs on `show.bs.tooltip`, before Bootstrap creates the popup.
That only happens when the tooltip is opened from code (`.tooltip('show')`).
A real hover or focus creates the popup before `show.bs.tooltip` fires, so users always see it styled.
The `react_table_tooltips` Playwright tests check this.
The planned `inserted.bs.tooltip` handler is still the more robust choice.

## Open questions

- Which input an alert created with `selector` sets.
  The documentation does not say.
  The Playwright test assumes the selector with `#` and `.` removed (`input$alert_selector` for `#alert_selector`),
  which is the id the handler already works out.
  To be decided in that bug's fix, and documented in `createPSAlert()`.

## Decision log

Decisions made during the work, newest last.

- Load order confirmed: `periscope2.js` loads as an ES module, after the app's `custom.js`, as proposed.
- The startup check uses markers only, with no known-versions table.
  Extensions register markers, not the texts of their old sections.
- The inline `<style>` tag that now loads between `periscope2.css` and the app's `custom.css`
  is `.shinyjs-hide { display: none !important; }`, added by `shinyjs::useShinyjs()`, which `add_ui_body()` calls.
  `periscope2.css` has no rule for `.shinyjs-hide`, and the rule's `!important` wins whatever the order,
  so loading the package CSS before it changes nothing.
- Apps created before 0.5.0 work unchanged until they are upgraded, with both copies of the package code running.
  Checked by running the `tests/e2e/` apps and the sample app with the pre-0.5.0 `custom.js` and `custom.css`:
  the Playwright tests give the same results as with the new stubs, the console shows no errors,
  and the `layout_css` screenshots match.
- The blank template's CSS had the application header rules (`.app_header_container` and `a#app_info`) twice,
  with conflicting values.
  `periscope2.css` keeps the second copy, which is the one that applied, and the one the sample app template had,
  so the header looks the same.
- An extension's JavaScript runs after `periscope2.js` only if it is also a module:
  a classic script runs as soon as it is parsed, before the module, even when its tag comes later.
  The `register_extension()` documentation says to give the extension's script `type = "module"`.
- `register_extension()` refuses the dependency name `periscope2`, and a name another registered extension already uses,
  because htmltools keeps only one dependency per name.
- `register_extension()`'s argument for the markers of old blocks is named `legacy_blocks`,
  so the name says it is only for migrating older apps.
  Each entry is one marked block (`file`, `start`, `end`), and an extension can register any number of them.
- The `tests/e2e/` apps can have their own `www/css/custom.css` and `www/js/custom.js`, holding only app code.
  The launcher copies them over the generated stubs and stops on any other file in a test app's `www/`.
  The `load_order` app uses this to check the load order of periscope2's, an extension's and the app's files.
- The `load_order` app does not use `initializeReactTableTooltips()` to tell whether `periscope2.js` has run,
  because the function is removed in 0.6.0.
  The app's `custom.js` and the extension's `ext.js` record `document.readyState` when they run,
  and one Playwright test adds a line to the served `periscope2.js` with `page.route()` to record when it runs.
- The bug fixes come before the unit tests, each as its own task and pull request, not after them.
  The team checks bug fixes by hand with the steps to reproduce,
  and the Playwright tests already cover most of the confirmed bugs, with the fixes adding tests for the rest,
  so the fixes do not need the unit tests.
  Most bugs that were not confirmed are in code a fix removes.
  The busy indicator bugs are fixed in their own bug fix, not during modernization.
  The unit tests still come before modernization.
- Prettier uses 4-space indentation, single quotes and a 120-character line width, as the code already did.
  CSS keeps double quotes, which `periscope2.css` already used and which are the usual style in CSS.
  Its other settings are the defaults.
- ESLint uses its recommended rules, `prefer-template`, and `eslint-plugin-es-x`'s
  `restrict-to-es2022` and `restrict-to-es2022-intl-api` configs.
  The es-x `aggressive` setting is on, because without it es-x flags a newer built-in method,
  such as `Array.prototype.findLast()`, only when it can tell the type of the object it is called on,
  which in this code it rarely can.
- `no-var`, `prefer-const`, `prefer-arrow-callback` and `eqeqeq` fail on the current code,
  so they are left off and turned on in the JavaScript modernization.
  They are listed, commented out, in `eslint.config.mjs`.
- The CircleCI linter job runs ESLint only, in the official `node:24` image.
- ESLint and Prettier cover all the JavaScript and CSS in the package, not only `periscope2.js` and `periscope2.css`:
  the app templates, the tests and test apps in `tests/`, `vignettes/style.css` and the `*.mjs` configs.
  Generated files in `docs/` are left out.
  Browser code (`inst/` and the test apps' `*.js`) is limited to ES2022.
  Node code (the configs and the Playwright tests) is not.
- `no-var`, `prefer-const`, `prefer-arrow-callback` and `eqeqeq` are on for all the JavaScript,
  except `periscope2.js` and the sample app's `custom.js`, which have not been modernized yet.
  They are off for those two files until the JavaScript modernization.
  This replaces the earlier entry that left them off everywhere.
- es-x's `aggressive` setting flags every `forEach`, `map`, `filter` and so on as an ES2025 iterator helper
  unless the code shows it is called on an array, so a NodeList or a jQuery object is flagged.
  The iterator helper rules for the 8 names that are also array methods are turned off.
  `drop`, `take` and `toArray` are still flagged, and so is every other method newer than ES2022.
  Turning `aggressive` off would have stopped flagging those as well, such as `findLast()` and `toSorted()`.
- The CircleCI linter job also runs Prettier's format check, so an unformatted file fails CI.
  This replaces the earlier entry that it runs ESLint only.
- No JavaScript unit tests.
  `periscope2.js` exports no functions, and its three features (the busy indicator, the alert handler
  and the download button tooltips) are wiring between Shiny and the page.
  The Playwright tests check all of it, and each planned bug fix, in a real browser with the real R side.
  Unit tests could only drive the whole file through a stand-in for Shiny, so they would mostly repeat them,
  while adding jsdom, pinned copies of jQuery and Bootstrap, and a Shiny stand-in to maintain.
  Vitest was set up and then removed.
  This replaces the plan for a unit test step between the bug fixes and modernization,
  and the earlier entry that places the unit tests before modernization.
