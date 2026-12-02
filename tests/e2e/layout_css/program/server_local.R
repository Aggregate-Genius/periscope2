# Test app: page layout and package CSS

# Bar chart of the layout table data, shown in the downloadablePlot and downloaded as png
layout_plot <- function() {
    ggplot2::ggplot(layout_table_data(), ggplot2::aes(x = area, y = total)) +
        ggplot2::geom_col(fill = "steelblue") +
        ggplot2::theme_minimal()
}

downloadableReactTable(id                 = "layout_react_table",
                       table_data         = layout_table_data,
                       file_name_root     = "layout_react_table",
                       download_data_fxns = list(csv = layout_table_data, tsv = layout_table_data),
                       table_height       = 250,
                       logger             = ss_userAction.Log)

downloadableTable(id               = "layout_dt_table",
                  logger           = ss_userAction.Log,
                  filenameroot     = "layout_dt_table",
                  downloaddatafxns = list(csv = layout_table_data, tsv = layout_table_data),
                  tabledata        = layout_table_data)

downloadablePlot(id           = "layout_plot",
                 logger       = ss_userAction.Log,
                 filenameroot = "layout_plot",
                 aspectratio  = 1.5,
                 downloadfxns = list(png = layout_plot, csv = layout_table_data),
                 visibleplot  = layout_plot)

downloadFile(id           = "layout_download_single",
             logger       = ss_userAction.Log,
             filenameroot = "layout_single",
             datafxns     = list(csv = layout_table_data))

downloadFile(id           = "layout_download_multi",
             logger       = ss_userAction.Log,
             filenameroot = "layout_multi",
             datafxns     = list(csv = layout_table_data, tsv = layout_table_data))

output$layout_shiny_table <- shiny::renderTable(layout_table_data())

appReset(id     = "layout_reset",
         logger = ss_userAction.Log)
