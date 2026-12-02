# Test app: page layout and package CSS

add_ui_left_sidebar(sidebar_elements = list(
                        shiny::tags$p("Left sidebar"),
                        shiny::selectInput(inputId = "left_choice",
                                           label   = "A select input",
                                           choices = c("One", "Two", "Three")),
                        shiny::actionButton(inputId = "left_button", label = "A button")),
                    skin             = "light",
                    status           = "primary",
                    elevation        = 4,
                    collapsed        = FALSE,
                    minified         = FALSE,
                    expand_on_hover  = FALSE,
                    fixed            = TRUE)
