# Example app: header busy indicator

tasks_done <- shiny::reactiveVal(0)

shiny::observeEvent(input$long_task, {
    Sys.sleep(2)
    tasks_done(tasks_done() + 1)
})

shiny::observeEvent(input$short_task, {
    Sys.sleep(0.1)
    tasks_done(tasks_done() + 1)
})

output$tasks_done <- shiny::renderText(tasks_done())
