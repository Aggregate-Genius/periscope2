# Test app: download button tooltips on downloadableReactTable

# Data shown in every table, and downloaded from each one
table_data <- function() {
    data.frame(name  = c("alpha", "beta", "gamma"),
               value = c(1, 2, 3))
}

for (table_id in c("table_initial", "table_single", "table_later", "table_later_init")) {
    downloadableReactTable(id                 = table_id,
                           table_data         = table_data,
                           file_name_root     = table_id,
                           download_data_fxns = list(csv = table_data, tsv = table_data),
                           table_height       = 200,
                           logger             = ss_userAction.Log)
}

output$later_table <- shiny::renderUI({
    shiny::req(input$add_later)
    downloadableReactTableUI(id            = "table_later",
                             downloadtypes = c("csv", "tsv"),
                             hovertext     = "Download table C")
})

output$later_init_table <- shiny::renderUI({
    shiny::req(input$add_later_init)
    shiny::tagList(
        downloadableReactTableUI(id            = "table_later_init",
                                 downloadtypes = c("csv", "tsv"),
                                 hovertext     = "Download table D"),
        shiny::tags$script("initializeReactTableTooltips();"))
})
