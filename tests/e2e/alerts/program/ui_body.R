# Test app: alerts created with createPSAlert()
# Run from the package root: Rscript tests/e2e/run_app.R alerts
#
# Each button creates one alert in the area next to it. The table on the
# right shows the value the server receives for each alert: TRUE once it is
# shown, FALSE once it is closed.

alert_case <- function(button_id, label, target_id, description) {
    shiny::fluidRow(
        shiny::column(width = 3, shiny::actionButton(button_id, label, width = "100%")),
        shiny::column(width = 4, shiny::tags$small(description)),
        shiny::column(width = 5, shiny::div(id = target_id, class = "alert-target")))
}

alert_cases_box <- bs4Dash::box(
    id          = "alert_cases_box",
    title       = "Alert cases",
    width       = 8,
    collapsible = FALSE,
    shiny::tags$p("The server values table shows 'not set' for each alert until its button is clicked."),
    shiny::tags$ol(
        shiny::tags$li("Click each button. Its alert appears to the right of it, and its value",
                       "in the server values table changes to TRUE."),
        shiny::tags$li("Close each closable alert with its x button. Its value changes to FALSE.")),
    alert_case("btn_primary", "Primary", "alert_primary",
               "Title, status 'primary', closable. Info icon."),
    alert_case("btn_success", "Success", "alert_success",
               "Title, status 'success', closable. Check icon."),
    alert_case("btn_info", "Info", "alert_info",
               "Title, status 'info', closable. Info icon."),
    alert_case("btn_warning", "Warning", "alert_warning",
               "Title, status 'warning', closable. Warning icon."),
    alert_case("btn_danger", "Danger", "alert_danger",
               "Title, status 'danger', closable, elevation 3. Ban icon and a shadow."),
    alert_case("btn_untitled", "No title", "alert_untitled",
               "No title, status 'info', closable. Icon sits in front of the content."),
    alert_case("btn_not_closable", "Not closable", "alert_not_closable",
               "Title, status 'success', not closable. No x button."),
    alert_case("btn_width", "Width 6", "alert_width",
               "Title, status 'primary', closable, width 6. Alert takes half the area."),
    alert_case("btn_selector", "By selector", "alert_selector",
               "Created with selector = '#alert_selector' in place of id."),
    alert_case("btn_duplicate", "Duplicate", "alert_duplicate",
               "Click twice. Only one alert appears, and the browser console warns."),
    alert_case("btn_unknown_status", "Unknown status", "alert_unknown_status",
               "Status 'unknown'. The browser console warns about the status."))

alert_values_box <- bs4Dash::box(
    id          = "alert_values_box",
    title       = "Server values",
    width       = 4,
    collapsible = FALSE,
    shiny::tableOutput("alert_values"))

add_ui_body(list(shiny::fluidRow(alert_cases_box, alert_values_box)))
