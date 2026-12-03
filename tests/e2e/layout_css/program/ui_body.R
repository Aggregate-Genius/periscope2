# Test app: page layout and package CSS
# Run from the package root: Rscript tests/e2e/launcher.R layout_css
#
# Shows the page parts that the package CSS styles, with fixed data, so the
# page looks the same on every run. Used for screenshot references.

add_ui_body(list(
    shiny::fluidRow(
        bs4Dash::box(
            id          = "box_instructions",
            title       = "Layout and styles",
            width       = 12,
            collapsible = FALSE,
            shiny::tags$ul(
                shiny::tags$li("Click the header title. The application info dialog opens."),
                shiny::tags$li("Open the right sidebar with the icon at the right of the header."),
                shiny::tags$li("Hover over each download button, then open the multi-type ones."),
                shiny::tags$li("Hover over the tooltip icon next to 'Tooltip label'.")),
            ui_tooltip(id    = "layout_tip",
                       label = "Tooltip label",
                       text  = "Tooltip text"))),
    shiny::fluidRow(
        bs4Dash::box(
            id          = "box_react_table",
            title       = "downloadableReactTable",
            width       = 6,
            collapsible = FALSE,
            downloadableReactTableUI(id            = "layout_react_table",
                                     downloadtypes = c("csv", "tsv"),
                                     hovertext     = "Download react table")),
        bs4Dash::box(
            id          = "box_dt_table",
            title       = "downloadableTable",
            width       = 6,
            collapsible = FALSE,
            downloadableTableUI(id            = "layout_dt_table",
                                downloadtypes = c("csv", "tsv"),
                                hovertext     = "Download DT table"))),
    shiny::fluidRow(
        bs4Dash::box(
            id          = "box_plot",
            title       = "downloadablePlot",
            width       = 6,
            collapsible = FALSE,
            downloadablePlotUI(id                 = "layout_plot",
                               downloadtypes      = c("png", "csv"),
                               download_hovertext = "Download plot",
                               height             = "300px")),
        bs4Dash::box(
            id          = "box_other",
            title       = "Download buttons, shiny table, app reset",
            width       = 6,
            collapsible = FALSE,
            # div, not p: the multi-type button holds a <ul>, which the browser moves out of a <p>
            shiny::div("Single download type: ",
                       downloadFileButton(id            = "layout_download_single",
                                          downloadtypes = c("csv"),
                                          hovertext     = "Download CSV")),
            shiny::div("Multiple download types: ",
                       downloadFileButton(id            = "layout_download_multi",
                                          downloadtypes = c("csv", "tsv"),
                                          hovertext     = "Download data")),
            shiny::tableOutput("layout_shiny_table"),
            appResetButton("layout_reset")))
))
