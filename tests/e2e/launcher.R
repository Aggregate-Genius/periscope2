# Launcher for the end-to-end test apps in tests/e2e/
#
# Each test app folder holds only that app's own files: its program/ files and,
# when it needs them, its own www/css/custom.css and www/js/custom.js.
# This script builds a complete app from the current package templates and
# the package source, so the apps always use the package code as it is now:
#
#   1. loads the package source with pkgload::load_all()
#   2. creates a blank app with create_application() in a new temp folder
#      (with a left or right sidebar when the test app has ui_left_sidebar.R
#      or ui_right_sidebar.R)
#   3. copies the test app's program/ files over the generated ones
#   4. copies the test app's www/css/custom.css and www/js/custom.js, when it
#      has them, over the generated stubs
#   5. sets the header title in program/ui_header.R to the first line of the
#      test app's title.txt, or to the app name when there is no title.txt
#   6. runs the app
#
# A test app's www/ files hold only app code: the package JavaScript and CSS
# reach the app the same way they reach any generated app. Any other file in
# a test app's www/ folder is an error.
#
# Usage, from the package root:
#   Rscript tests/e2e/launcher.R <app> [port]
#
# Or in an R session started in the package root:
#   source("tests/e2e/launcher.R")
#   run_test_app()      # lists the test apps
#   run_test_app("alerts")

#' test_apps
#'   Lists the test apps: the folders in tests/e2e/ that hold a program/ folder
#'
#' @param pkg_root path to the package root
#'
#' @return character vector of test app names
test_apps <- function(pkg_root = ".") {
    basename(dirname(Sys.glob(file.path(pkg_root, "tests", "e2e", "*", "program"))))
}

#' test_app_title
#'   Gets a test app's header title: the first line of its title.txt, or the
#'   app name when it has no title.txt
#'
#' @param app_dir path to the test app folder, the one that holds program/
#'
#' @return the title, a single string
test_app_title <- function(app_dir) {
    title_file <- file.path(app_dir, "title.txt")
    if (!file.exists(title_file)) {
        return(basename(app_dir))
    }
    trimws(readLines(title_file, n = 1, warn = FALSE))
}

#' set_test_app_title
#'   Replaces the blank template's placeholder header title in a generated app's
#'   ui_header.R. Stops when the placeholder is not there, so a change to the
#'   template text shows up as an error and not as the old title
#'
#' @param header_file path to the generated app's program/ui_header.R
#' @param title       header title to set
#'
#' @return nothing useful. Called for its effect on header_file
set_test_app_title <- function(header_file, title) {
    placeholder <- "\"Set using add_ui_header() in program/ui_header.R\""
    lines       <- readLines(header_file, warn = FALSE)
    found       <- grepl(placeholder, lines, fixed = TRUE)

    if (sum(found) != 1) {
        stop("Expected the placeholder title ", placeholder, " once in ", header_file,
             ", found it ", sum(found), " times. Update set_test_app_title() in ",
             "tests/e2e/launcher.R to match the template.", call. = FALSE)
    }

    lines[found] <- sub(placeholder, deparse(title), lines[found], fixed = TRUE)
    writeLines(lines, header_file)
}

#' copy_test_app_www
#'   Copies a test app's www/css/custom.css and www/js/custom.js, when it has
#'   them, over the generated app's stubs. Stops when the test app's www/ folder
#'   holds any other file, so it is not silently left out
#'
#' @param app_dir    path to the test app folder, the one that holds program/
#' @param target_dir path to the generated app folder
#'
#' @return nothing useful. Called for its effect on target_dir
copy_test_app_www <- function(app_dir, target_dir) {
    www_dir <- file.path(app_dir, "www")
    allowed <- c("css/custom.css", "js/custom.js")
    found   <- list.files(www_dir, recursive = TRUE, all.files = TRUE)
    other   <- setdiff(found, allowed)

    if (length(other) > 0) {
        stop("Test app www/ folders may hold only ", paste(allowed, collapse = " and "),
             ". Found in ", www_dir, ": ", paste(other, collapse = ", "), call. = FALSE)
    }

    for (file in found) {
        file.copy(from = file.path(www_dir, file), to = file.path(target_dir, "www", file), overwrite = TRUE)
    }
}

#' run_test_app
#'   Builds a test app from the current package source and templates, and runs it
#'
#' @param app            name of the test app to run. When NULL, lists the test apps
#' @param port           port to run the app on. When NULL, uses the shiny.port option
#' @param pkg_root       path to the package root
#' @param launch_browser whether to open the app in a browser
#'
#' @return the test app names, invisibly, when app is NULL. Otherwise it does not
#'         return until the app stops
run_test_app <- function(app            = NULL,
                         port           = NULL,
                         pkg_root       = ".",
                         launch_browser = interactive()) {
    apps <- test_apps(pkg_root)

    if (is.null(app)) {
        message("Test apps: ", paste(apps, collapse = ", "), "\n",
                "Run one with run_test_app(\"<app>\").")
        return(invisible(apps))
    }

    apps_dir    <- file.path(pkg_root, "tests", "e2e")
    program_dir <- file.path(apps_dir, app, "program")

    if (!dir.exists(program_dir)) {
        stop("No test app '", app, "' in ", apps_dir, ". Available: ",
             paste(apps, collapse = ", "), call. = FALSE)
    }

    # export_all = FALSE, so apps see only the exported functions, as with library(periscope2)
    pkgload::load_all(pkg_root, export_all = FALSE, helpers = FALSE, quiet = TRUE)

    app_parent <- tempfile("periscope2_e2e_")
    dir.create(app_parent)
    suppressMessages(
        periscope2::create_application(
            name          = app,
            location      = app_parent,
            left_sidebar  = file.exists(file.path(program_dir, "ui_left_sidebar.R")),
            right_sidebar = file.exists(file.path(program_dir, "ui_right_sidebar.R"))))

    app_dir   <- file.path(app_parent, app)
    app_files <- list.files(program_dir, recursive = TRUE)
    for (file in app_files) {
        target <- file.path(app_dir, "program", file)
        dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
        file.copy(from = file.path(program_dir, file), to = target, overwrite = TRUE)
    }

    copy_test_app_www(file.path(apps_dir, app), app_dir)

    if (!("ui_header.R" %in% app_files)) {
        set_test_app_title(file.path(app_dir, "program", "ui_header.R"),
                           test_app_title(file.path(apps_dir, app)))
    }

    if (is.null(port)) {
        port <- getOption("shiny.port")
    } else {
        port <- as.integer(port)
    }

    message("Running test app '", app, "' from ", app_dir)
    shiny::runApp(app_dir,
                  port           = port,
                  host           = "127.0.0.1",
                  launch.browser = launch_browser)
}

if (!interactive() && (sys.nframe() == 0)) {
    args <- commandArgs(trailingOnly = TRUE)
    if (length(args) < 1) {
        stop("Usage: Rscript tests/e2e/launcher.R <app> [port]\n",
             "Test apps: ", paste(test_apps(), collapse = ", "), call. = FALSE)
    }
    port <- NULL
    if (length(args) > 1) {
        port <- args[2]
    }
    run_test_app(app = args[1], port = port)
}
