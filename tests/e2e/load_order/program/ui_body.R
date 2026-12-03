# Test app: load order of periscope2's files, an extension's files and the app's files
# Run from the package root: Rscript tests/e2e/launcher.R load_order

add_ui_body(list(
    bs4Dash::box(
        id          = "load_order_box",
        title       = "Load order",
        width       = 12,
        collapsible = FALSE,
        shiny::tags$p("This app registers a test extension, load_order_test_ext, with register_extension().",
                      "The page loads periscope2's files, then the extension's, then the app's",
                      "www/css/custom.css and www/js/custom.js."),
        shiny::tags$ol(
            shiny::tags$li("In the browser's developer tools, the <head> lists periscope2.css, then ext.css,",
                           "then css/custom.css, and periscope2.js before ext.js."),
            shiny::tags$li("The box below has the class help-block. Its computed padding is: left 12px",
                           "(periscope2.css), right 25px (ext.css overrides periscope2.css) and top 30px",
                           "(custom.css overrides both)."),
            shiny::tags$li("The script order below is: custom.js, before periscope2.js has run, then the",
                           "extension, after periscope2.js has run."),
            shiny::tags$li("The console shows no errors.")),
        shiny::div(id    = "css_probe",
                   class = "help-block",
                   style = "border: 1px dashed #999;",
                   "CSS probe (class help-block)"),
        shiny::tags$p(shiny::tags$br(),
                      "Script order: ",
                      shiny::tags$span(id = "js_order")))
))
