# Example app: download button tooltips on downloadableReactTable
# Run from the package root: Rscript tests/example/run_example.R react_table_tooltips
#
# A styled tooltip is white with dark text, above the button. Without a
# Bootstrap tooltip, the browser shows its own plain tooltip after a delay,
# in the operating system's style (grey, below the pointer on macOS).
#
# Check the tables in order A, B, C, D: adding table D calls
# initializeReactTableTooltips(), which also sets up table C's tooltip.

table_box <- function(box_id, title, instructions, ...) {
    bs4Dash::box(id          = box_id,
                 title       = title,
                 width       = 6,
                 collapsible = FALSE,
                 shiny::tags$p(instructions),
                 ...)
}

add_ui_body(list(
    shiny::fluidRow(
        table_box("box_initial",
                  "A: table on page load, two download types",
                  "Hover over the download button. A styled tooltip 'Download table A' appears.",
                  downloadableReactTableUI(id            = "table_initial",
                                           downloadtypes = c("csv", "tsv"),
                                           hovertext     = "Download table A")),
        table_box("box_single",
                  "B: table on page load, one download type",
                  paste("Hover over the download button. A styled tooltip 'Download table B' should appear.",
                        "Known bug: only the browser's plain tooltip appears."),
                  downloadableReactTableUI(id            = "table_single",
                                           downloadtypes = c("csv"),
                                           hovertext     = "Download table B"))),
    shiny::fluidRow(
        table_box("box_later",
                  "C: table added after page load",
                  paste("Before adding table D, click 'Add table C', then hover over its download button.",
                        "A styled tooltip 'Download table C' should appear.",
                        "Known bug: only the browser's plain tooltip appears.",
                        "Adding table D also sets up this tooltip, so check C first."),
                  shiny::actionButton("add_later", "Add table C"),
                  shiny::uiOutput("later_table")),
        table_box("box_later_init",
                  "D: table added after page load, app calls initializeReactTableTooltips()",
                  paste("Click 'Add table D', then hover over its download button.",
                        "The app calls initializeReactTableTooltips() after adding the table,",
                        "as existing apps do to work around the missing tooltip.",
                        "A styled tooltip 'Download table D' appears.",
                        "The call sets up every table on the page, so table C's tooltip now works too."),
                  shiny::actionButton("add_later_init", "Add table D"),
                  shiny::uiOutput("later_init_table")))
))
