# Test app: load order of periscope2's files, an extension's files and the app's files
# Run from the package root: Rscript tests/e2e/launcher.R load_order

add_ui_body(list(
    bs4Dash::box(
        id          = "load_order_box",
        title       = "Load order",
        width       = 12,
        collapsible = FALSE,
        shiny::HTML(paste(
            "<p>This app registers a test extension, <code>load_order_test_ext</code>, with",
            "<code>register_extension()</code>. The page should load periscope2's files first, then the",
            "extension's, then the app's own <code>www/css/custom.css</code> and <code>www/js/custom.js</code>.</p>",
            "<p>Open the browser's developer tools: right-click the page and choose Inspect.</p>",

            "<h5>1. Order in the page head</h5>",
            "<p>In the Elements panel, expand <code>&lt;head&gt;</code>. Other libraries' files come between the",
            "files below, so they are not next to each other, but from the top they come in this order:</p>",
            "<ul>",
            "<li>Stylesheets (<code>&lt;link&gt;</code>): <code>periscope2-&lt;version&gt;/periscope2.css</code>,",
            "then <code>load_order_test_ext-1.0.0/ext.css</code>, then, near the end of the head,",
            "<code>css/custom.css</code>.</li>",
            "<li>Scripts (<code>&lt;script&gt;</code>): <code>periscope2-&lt;version&gt;/periscope2.js</code>",
            "before <code>load_order_test_ext-1.0.0/ext.js</code>, both with <code>type=\"module\"</code>.",
            "<code>js/custom.js</code> comes later in the head, but runs first (see 3).</li>",
            "</ul>",

            "<h5>2. Which CSS rule wins</h5>",
            "<p>periscope2.css, ext.css and the app's custom.css each have a <code>.help-block</code> rule, so only",
            "their load order decides which value wins. Right-click the dashed box below and choose Inspect. In the",
            "Elements panel, open the Computed tab and type <code>padding</code> in its filter box. Expect:</p>",
            "<ul>",
            "<li><code>padding-left: 12px</code>: set only by periscope2.css.</li>",
            "<li><code>padding-right: 25px</code>: ext.css overrides periscope2.css's 15px.</li>",
            "<li><code>padding-top: 30px</code>: custom.css overrides ext.css's 20px and periscope2.css's 12px.</li>",
            "</ul>",
            "<p>The Styles tab shows the three <code>.help-block</code> rules, each with its file name. The values",
            "that lost are struck through.</p>")),
        shiny::div(id    = "css_probe",
                   class = "help-block",
                   style = "border: 1px dashed #999;",
                   "CSS probe (class help-block)"),
        shiny::HTML(paste(
            "<h5><br>3. Order the scripts run in</h5>",
            "<p>custom.js is a classic script, so it runs as soon as the browser reads it. periscope2.js and ext.js",
            "are modules, so they run after the whole page has been read, in the order they appear in the head.",
            "Expected: custom.js runs before periscope2.js, and ext.js after it.</p>",
            "<p>custom.js and ext.js each record when they run, and whether periscope2.js had run by then (it",
            "defines <code>window.initializeReactTableTooltips</code>). ext.js writes the record into the line",
            "below when it runs, so the line shows what happened as this page loaded. It is not fixed text.</p>",
            "<p><strong>Observed:</strong> <span id=\"js_order\">nothing recorded: ext.js has not run.</span></p>",
            "<p><strong>Expected:</strong> custom.js (before periscope2.js), then extension (after",
            "periscope2.js). The same record is in <code>window.loadOrderLog</code> in the Console.</p>",

            "<h5>4. Console</h5>",
            "<p>The Console tab shows no errors.</p>")))
))
