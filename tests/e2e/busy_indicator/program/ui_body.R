# Test app: header busy indicator
# Run from the package root: Rscript tests/e2e/launcher.R busy_indicator

add_ui_body(list(
    bs4Dash::box(
        id          = "busy_box",
        title       = "Busy indicator",
        width       = 12,
        collapsible = FALSE,
        shiny::tags$p("The busy indicator ('Working' and a spinner) sits at the left of the header.",
                      "It appears when the server has been busy for about a quarter of a second."),
        shiny::tags$ol(
            shiny::tags$li("Click 'Long task (2 seconds)'. The indicator appears shortly after the click",
                           "and disappears when the task finishes."),
            shiny::tags$li("Click 'Short task (0.1 seconds)'. The indicator does not appear.")),
        shiny::actionButton(inputId = "long_task", label = "Long task (2 seconds)"),
        shiny::actionButton(inputId = "short_task", label = "Short task (0.1 seconds)"),
        shiny::tags$p(shiny::tags$br(),
                      "Tasks finished: ",
                      shiny::textOutput("tasks_done", inline = TRUE)))
))
