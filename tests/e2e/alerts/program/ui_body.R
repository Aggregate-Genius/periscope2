# Test app: alerts created with createPSAlert()
# Run from the package root: Rscript tests/e2e/launcher.R alerts
#
# Each button creates one alert in the area next to it. The table on the
# right shows the value the server receives for each alert: TRUE once it is
# shown, FALSE once it is closed.

# One row of the alert cases box: the button, its description, and the area its alert appears in
alert_case <- function(button_id, label, target_id, description) {
    shiny::fluidRow(
        shiny::column(width = 3, shiny::actionButton(inputId = button_id, label = label, width = "100%")),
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
    shiny::tags$p(shiny::tags$strong("Known bugs:")),
    shiny::tags$ul(
        shiny::tags$li("Closing any alert with its x button shows a TypeError in the browser console.",
                       "The alert still closes and its server value still changes to FALSE."),
        shiny::tags$li("The 'By selector' alert's server value stays 'not set', both when it's shown and when it's closed."),
        shiny::tags$li("Clicking 'By selector' twice adds a second alert, with no console warning."),
        shiny::tags$li("The 'Unknown status' alert has no icon: its icon gets the class 'fa-undefined'.")),
    alert_case(button_id   = "btn_primary",
               label       = "Primary",
               target_id   = "alert_primary",
               description = "Title, status 'primary', closable. Info icon."),
    alert_case(button_id   = "btn_success",
               label       = "Success",
               target_id   = "alert_success",
               description = "Title, status 'success', closable. Check icon."),
    alert_case(button_id   = "btn_info",
               label       = "Info",
               target_id   = "alert_info",
               description = "Title, status 'info', closable. Info icon."),
    alert_case(button_id   = "btn_warning",
               label       = "Warning",
               target_id   = "alert_warning",
               description = "Title, status 'warning', closable. Warning icon."),
    alert_case(button_id   = "btn_danger",
               label       = "Danger",
               target_id   = "alert_danger",
               description = "Title, status 'danger', closable, elevation 3. Ban icon and a shadow."),
    alert_case(button_id   = "btn_untitled",
               label       = "No title",
               target_id   = "alert_untitled",
               description = "No title, status 'info', closable. Icon sits in front of the content."),
    alert_case(button_id   = "btn_not_closable",
               label       = "Not closable",
               target_id   = "alert_not_closable",
               description = "Title, status 'success', not closable. No x button."),
    alert_case(button_id   = "btn_width",
               label       = "Width 6",
               target_id   = "alert_width",
               description = "Title, status 'primary', closable, width 6. Alert takes half the area."),
    alert_case(button_id   = "btn_selector",
               label       = "By selector",
               target_id   = "alert_selector",
               description = "Created with selector = '#alert_selector' in place of id."),
    alert_case(button_id   = "btn_duplicate",
               label       = "Duplicate",
               target_id   = "alert_duplicate",
               description = "Click twice. Only one alert appears, and the browser console warns."),
    alert_case(button_id   = "btn_unknown_status",
               label       = "Unknown status",
               target_id   = "alert_unknown_status",
               description = "Status 'unknown'. The browser console warns about the status."))

alert_values_box <- bs4Dash::box(
    id          = "alert_values_box",
    title       = "Server values",
    width       = 4,
    collapsible = FALSE,
    shiny::tableOutput("alert_values"))

add_ui_body(list(shiny::fluidRow(alert_cases_box, alert_values_box)))
