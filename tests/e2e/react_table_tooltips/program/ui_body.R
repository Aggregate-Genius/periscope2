# Test app: download button tooltips on downloadableReactTable
# Run from the package root: Rscript tests/e2e/launcher.R react_table_tooltips
#
# A styled tooltip is white with dark text, above the button. Without a
# Bootstrap tooltip, the browser shows its own plain tooltip after a delay,
# in the operating system's style (grey, below the pointer on macOS).
#
# Check the tables in order A, B, C, D: adding table D calls
# initializeReactTableTooltips(), which also sets up table C's tooltip.

# A box for one table case, with its instructions above the table UI passed in ...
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
        table_box(box_id       = "box_initial",
                  title        = "A: table on page load, two download types",
                  instructions = "Hover over the download button. A styled tooltip 'Download table A' appears.",
                  downloadableReactTableUI(id            = "table_initial",
                                           downloadtypes = c("csv", "tsv"),
                                           hovertext     = "Download table A")),
        table_box(box_id       = "box_single",
                  title        = "B: table on page load, one download type",
                  instructions = paste("Hover over the download button. A styled tooltip 'Download table B' should appear.",
                                       "Known bug: only the browser's plain tooltip appears."),
                  downloadableReactTableUI(id            = "table_single",
                                           downloadtypes = c("csv"),
                                           hovertext     = "Download table B"))),
    shiny::fluidRow(
        table_box(box_id       = "box_later",
                  title        = "C: table added after page load",
                  instructions = paste("Before adding table D, click 'Add table C', then hover over its download button.",
                                       "A styled tooltip 'Download table C' should appear.",
                                       "Known bug: only the browser's plain tooltip appears.",
                                       "Adding table D also sets up this tooltip, so check C first."),
                  shiny::actionButton(inputId = "add_later", label = "Add table C"),
                  shiny::uiOutput("later_table")),
        table_box(box_id       = "box_later_init",
                  title        = "D: table added after page load, app calls initializeReactTableTooltips()",
                  instructions = paste("Click 'Add table D', then hover over its download button.",
                                       "The app calls initializeReactTableTooltips() after adding the table,",
                                       "as existing apps do to work around the missing tooltip.",
                                       "A styled tooltip 'Download table D' appears.",
                                       "The call sets up every table on the page, so table C's tooltip now works too."),
                  shiny::actionButton(inputId = "add_later_init", label = "Add table D"),
                  shiny::uiOutput("later_init_table")))
))
