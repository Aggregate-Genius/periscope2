# Example app: page layout and package CSS

add_ui_right_sidebar(sidebar_elements = list(
                         shiny::tags$p("Right sidebar"),
                         shiny::checkboxInput("right_check", "A checkbox", value = TRUE)),
                     collapsed        = TRUE,
                     overlay          = TRUE,
                     skin             = "light",
                     pinned           = FALSE)
