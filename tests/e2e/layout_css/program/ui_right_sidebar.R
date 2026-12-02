# Test app: page layout and package CSS

add_ui_right_sidebar(sidebar_elements = list(
                         shiny::tags$p("Right sidebar"),
                         shiny::checkboxInput(inputId = "right_check", label = "A checkbox", value = TRUE)),
                     collapsed        = TRUE,
                     overlay          = TRUE,
                     skin             = "light",
                     pinned           = FALSE)
