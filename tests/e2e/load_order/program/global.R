# Test app: load order of periscope2's files, an extension's files and the app's files
# Same as the blank template's program/global.R, plus a test extension registered with
# register_extension(). Its files are in program/extension/, which the launcher copies
# with the other program/ files. Shiny runs the app from the app folder, so the path
# is relative to it. global.R runs before ui.R builds the dashboard.

library(shiny)
library(periscope2)
library(waiter)
library(shinyWidgets)
library(shinyjs)

set_app_parameters(app_info          = NULL,
                   log_level         = "DEBUG",
                   app_version       = "1.0.0",
                   loading_indicator = list(html = tagList(spin_1(), "Loading ..."), color = "rgba(22, 65, 124, 0.3)"))

register_extension(
    name       = "load_order_test_ext",
    dependency = htmltools::htmlDependency(
        name       = "load_order_test_ext",
        version    = "1.0.0",
        src        = normalizePath(file.path("program", "extension")),
        script     = list(src = "ext.js", type = "module"),
        stylesheet = "ext.css"))
