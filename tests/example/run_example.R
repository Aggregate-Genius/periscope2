# Launcher for the example apps in tests/example/
#
# Each example app folder holds only that app's own files under program/.
# This script builds a complete app from the current package templates and
# the package source, so the apps always use the package code as it is now:
#
#   1. loads the package source with pkgload::load_all()
#   2. creates a blank app with create_application() in a new temp folder
#      (with a left or right sidebar when the example has ui_left_sidebar.R
#      or ui_right_sidebar.R)
#   3. copies the example's program/ files over the generated ones
#   4. runs the app
#
# Example apps must not include www/ files: the package JavaScript and CSS
# reach the app the same way they reach any generated app.
#
# Usage, from the package root:
#   Rscript tests/example/run_example.R <app> [port]
#
# Or in an R session started in the package root:
#   source("tests/example/run_example.R")
#   run_example("alerts")

run_example <- function(app,
                        port           = NULL,
                        pkg_root       = ".",
                        launch_browser = interactive()) {
    examples_dir <- file.path(pkg_root, "tests", "example")
    example_dir  <- file.path(examples_dir, app)
    program_dir  <- file.path(example_dir, "program")

    if (!dir.exists(program_dir)) {
        apps <- basename(dirname(Sys.glob(file.path(examples_dir, "*", "program"))))
        stop("No example app '", app, "' in ", examples_dir, ". Available: ",
             paste(apps, collapse = ", "), call. = FALSE)
    }

    # export_all = FALSE, so apps see only the exported functions, as with library(periscope2)
    pkgload::load_all(pkg_root, export_all = FALSE, helpers = FALSE, quiet = TRUE)

    app_parent <- tempfile("periscope2_example_")
    dir.create(app_parent)
    suppressMessages(
        periscope2::create_application(
            name          = app,
            location      = app_parent,
            left_sidebar  = file.exists(file.path(program_dir, "ui_left_sidebar.R")),
            right_sidebar = file.exists(file.path(program_dir, "ui_right_sidebar.R"))))

    app_dir <- file.path(app_parent, app)
    example_files <- list.files(program_dir, recursive = TRUE)
    for (file in example_files) {
        target <- file.path(app_dir, "program", file)
        dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
        file.copy(file.path(program_dir, file), target, overwrite = TRUE)
    }

    message("Running example app '", app, "' from ", app_dir)
    shiny::runApp(app_dir,
                  port           = if (is.null(port)) getOption("shiny.port") else as.integer(port),
                  host           = "127.0.0.1",
                  launch.browser = launch_browser)
}

if (!interactive() && sys.nframe() == 0L) {
    args <- commandArgs(trailingOnly = TRUE)
    if (length(args) < 1) {
        stop("Usage: Rscript tests/example/run_example.R <app> [port]", call. = FALSE)
    }
    run_example(app = args[1], port = if (length(args) > 1) args[2] else NULL)
}
