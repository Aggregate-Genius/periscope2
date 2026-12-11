# periscope2 0.5.0

## New Features

* New `register_extension()` for packages that build on periscope2:
  * An extension registers its own JavaScript and CSS, which periscope2 then adds to every app that loads the extension.
  * Its CSS comes after periscope2's CSS and before the app's `custom.css`, so app styles still override it.
  * When its JavaScript is an ES module (`type = "module"`), it runs after periscope2's JavaScript.
  * It can also register the start and end markers of the blocks its earlier versions put in apps' `custom.js` and `custom.css`.

## Enhancements

* periscope2's own JavaScript and CSS now ship in the package:
  * They load automatically in every app, through the `periscope2:::create_application_dashboard()` call that every app's `ui.R` already has.
  * They are no longer copied into apps' `www/js/custom.js` and `www/css/custom.css`.
  * New apps' `custom.js` and `custom.css` are short stubs for the app's own code.
  * Apps created with earlier versions still have the old package code in their own `custom.js` and `custom.css`. They keep working, with both copies running, until the old code is removed.

## Bug Fixes

* In the sample application, the tooltip of the "GGPlot Example w/Hover" plot now appears next to the hovered point, at any window width and on high-resolution displays. It used to appear far from the point.
  
-----

# periscope2 0.4.1

## New Features

* Made DT an optional dependency.
* `downloadableReactTable()` has a new `state_names` parameter to choose which `reactable` state values are tracked.

## Bug Fixes

* `downloadableReactTable()`:
  * Tables whose data has columns but zero rows are now shown, with their column headers and table options, instead of not being shown at all.
  * The download button is now shown when `download_data_fxns` are supplied, even when the table has zero rows.

-----

# periscope2 0.4.0

## New Features
- Bumped minimum R version to 4.2 to keep up with modern shiny/promises/httr2/testthat.

## Bug Fixes
- Fixed renv installation error 
- Fixed *?downloadableReactTable* module return value reactivity issue

-----

# periscope2 0.3.0

## New Features
- Added new module *?downloadableReactTable* based on reactable package and downloadFile module

## Enhancements
- Added openxlsx2 support while keeping openxlsx to support legacy apps and backwards compatibility. writexl package is used as last resort.
- Updated *?logViewerOutput* module to display log data using *?downloadableReactTable*.
- Added loglevel filtering according to level chosen- Added loglevel filtering according to level chosen
- Added new feature to *?downloadFile* module to control whether row names are to be written for tabular data.

-----

# periscope2 0.2.4

## Enhancements

- Updated `set_app_parameters` method documentation to displayed html tags correctly
- Updated package documentation to fix `docType` deprecation warning
- Updated `logger` module internal documentation

-----

# periscope2 0.2.3

## Enhancements

- Re-factored header layout to be more flexible with menu items
- Updated modules default values
- **downloadableTable** module server parameters "filenameroot" can now support character,  reactive expression or a function to return file name
- Introduced `load_announcements` method to create announcement alert at predefined generated app ui div
- Deprecated `title` parameter in `set_app_parameters`, use `periscope2::add_ui_header(title)` instead

## Bug Fixes

- Hide download button if `downloaddatafxn` or `downloadtypes` are empty for `downloadableTable` module
- Hide download button if `downloadfxns` or `downloadtypes` are empty for `downloadablePlot` module
- Capitalized left tooltip text

-----

# periscope2 0.2.2

## New Features

- Introduced application theme configuration file generator RStudio add-in
- Enabled full usage of bootstrap4 variables customization in `periscope_style.yaml` (refer to `vignette("migrate_to_v0_2_0", package = "periscope2")`)

## Enhancements

- Allowed header to have navbar menu
- Renamed `createAlert` method to be `createPSAlert` to avoid confusion with `bs4Dash::createAlert` (refer to `vignette("migrate_to_v0_2_0", package = "periscope2")`)
- Display alert with status icon correctly when there is no alert title
- Allowed html tags inside tooltip function

-----

# periscope2 0.1.4

## New Features

- Introduced Announcements configuration file generator RStudio add-in

## Enhancements

- Used `shinyWidgets::show_alert` to display application info
- Relocated Announcements and header alerts bar to be above navbar instead of inside it
- Updated sidebars related CSS to avoid CX z-index issues
- Updated sample app default theme colors to improve accessibility

## Bug Fixes

- Fixed non working Announcements and ResetApp modules in sample application
- Fixed updating selected rows issue in downloadable table module

-----

# periscope2 0.1.3
## Enhancements
 
  - Removed operator ":::" usage from documentation examples
  - Formatted documentation examples to have less blank spaces and be human readable at the same time as much as possible

-----

# periscope2 0.1.2

## Enhancements

- Updated shiny modules examples to be executable in an interactive environment

-----

# periscope2 0.1.1

## Enhancements

- DESCRIPTION file changes:
  - Applied CRAN review notes for listed packages names in title and description fields
  - Rephrased "Description" Field and added references to mentioned APIs
- Package documentation changes:
  - Updated different functions documentations with runnable example
- Package code changes:
  - Refactored any global assignment "<<-" usage, no code is modifying the global environment
  - Refactored `installed.packages` function usage and used `find.package` function

-----

# periscope2 0.1.0

* Initial CRAN release

