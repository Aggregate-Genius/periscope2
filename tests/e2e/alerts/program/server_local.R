# Test app: alerts created with createPSAlert()

alert_ids <- c("alert_primary", "alert_success", "alert_info", "alert_warning", "alert_danger",
               "alert_untitled", "alert_not_closable", "alert_width", "alert_selector",
               "alert_duplicate", "alert_unknown_status")

shiny::observeEvent(input$btn_primary, {
    createPSAlert(id      = "alert_primary",
                  options = list(title    = "Primary",
                                 status   = "primary",
                                 closable = TRUE,
                                 content  = "Primary alert content"))
})

shiny::observeEvent(input$btn_success, {
    createPSAlert(id      = "alert_success",
                  options = list(title    = "Success",
                                 status   = "success",
                                 closable = TRUE,
                                 content  = "Success alert content"))
})

shiny::observeEvent(input$btn_info, {
    createPSAlert(id      = "alert_info",
                  options = list(title    = "Info",
                                 status   = "info",
                                 closable = TRUE,
                                 content  = "Info alert content"))
})

shiny::observeEvent(input$btn_warning, {
    createPSAlert(id      = "alert_warning",
                  options = list(title    = "Warning",
                                 status   = "warning",
                                 closable = TRUE,
                                 content  = "Warning alert content"))
})

shiny::observeEvent(input$btn_danger, {
    createPSAlert(id      = "alert_danger",
                  options = list(title     = "Danger",
                                 status    = "danger",
                                 closable  = TRUE,
                                 elevation = 3,
                                 content   = "Danger alert content"))
})

shiny::observeEvent(input$btn_untitled, {
    createPSAlert(id      = "alert_untitled",
                  options = list(status   = "info",
                                 closable = TRUE,
                                 content  = "Untitled alert content"))
})

shiny::observeEvent(input$btn_not_closable, {
    createPSAlert(id      = "alert_not_closable",
                  options = list(title    = "Not closable",
                                 status   = "success",
                                 closable = FALSE,
                                 content  = "Not closable alert content"))
})

shiny::observeEvent(input$btn_width, {
    createPSAlert(id      = "alert_width",
                  options = list(title    = "Width 6",
                                 status   = "primary",
                                 closable = TRUE,
                                 width    = 6,
                                 content  = "Half-width alert content"))
})

shiny::observeEvent(input$btn_selector, {
    createPSAlert(selector = "#alert_selector",
                  options  = list(title    = "By selector",
                                  status   = "warning",
                                  closable = TRUE,
                                  content  = "Selector alert content"))
})

shiny::observeEvent(input$btn_duplicate, {
    createPSAlert(id      = "alert_duplicate",
                  options = list(title    = "Duplicate",
                                 status   = "info",
                                 closable = TRUE,
                                 content  = "Only one of these should appear"))
})

shiny::observeEvent(input$btn_unknown_status, {
    createPSAlert(id      = "alert_unknown_status",
                  options = list(title    = "Unknown status",
                                 status   = "unknown",
                                 closable = TRUE,
                                 content  = "Unknown status alert content"))
})

output$alert_values <- shiny::renderTable({
    data.frame(alert = alert_ids,
               value = vapply(X         = alert_ids,
                              FUN       = function(id) {
                                  value <- input[[id]]
                                  if (is.null(value)) {
                                      "not set"
                                  } else {
                                      as.character(value)
                                  }
                              },
                              FUN.VALUE = character(1)))
})
