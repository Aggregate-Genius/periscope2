# Test app: page layout and package CSS
# Same as the blank template's program/global.R, plus app_info, so the header
# title is a link that opens the application info dialog.

library(shiny)
library(periscope2)
library(waiter)
library(shinyWidgets)
library(shinyjs)

set_app_parameters(app_info          = HTML("Application info dialog for the layout_css test app."),
                   log_level         = "DEBUG",
                   app_version       = "1.0.0",
                   loading_indicator = list(html = tagList(spin_1(), "Loading ..."), color = "rgba(22, 65, 124, 0.3)"))

# Fixed data for the tables, the plot and the downloads, so screenshots are the same on every run
layout_table_data <- function() {
    data.frame(area   = c("North", "South", "East", "West"),
               change = c(12, -4, 7, 0),
               total  = c(120, 95, 143, 88))
}
