# Example app: page layout and package CSS

add_ui_left_sidebar(sidebar_elements = list(
                        shiny::tags$p("Left sidebar"),
                        shiny::selectInput("left_choice", "A select input", choices = c("One", "Two", "Three")),
                        shiny::actionButton("left_button", "A button")),
                    skin             = "light",
                    status           = "primary",
                    elevation        = 4,
                    collapsed        = FALSE,
                    minified         = FALSE,
                    expand_on_hover  = FALSE,
                    fixed            = TRUE)
