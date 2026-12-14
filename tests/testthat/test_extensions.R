context("periscope2 extensions")

# Runs code with an empty extension registry, and puts the registry back afterwards
with_empty_registry <- function(code) {
    old_registry <- .g_extensions$registry
    on.exit({
        .g_extensions$registry <- old_registry
    }, add = TRUE)
    .reset_extensions()
    force(code)
}

# Runs code with the dashboard UI parts set, and puts the framework options back afterwards
with_dashboard_ui <- function(code) {
    old_opts <- shiny::isolate(shiny::reactiveValuesToList(.g_opts))
    on.exit({
        for (opt in names(old_opts)) {
            .g_opts[[opt]] <- old_opts[[opt]]
        }
    }, add = TRUE)
    add_ui_header()
    add_ui_left_sidebar()
    add_ui_body()
    add_ui_footer()
    force(code)
}

# Builds an htmlDependency called name, with a module script and a stylesheet
make_dependency <- function(name) {
    htmltools::htmlDependency(name       = name,
                              version    = "1.0.0",
                              src        = c(href = name),
                              script     = list(src = paste0(name, ".js"), type = "module"),
                              stylesheet = paste0(name, ".css"))
}

# Builds a legacy block entry for file, with start and end markers made from label
make_legacy_block <- function(file, label) {
    list(file  = file,
         start = paste("start of", label),
         end   = paste("end of", label))
}

dependency_names <- function(dependencies) {
    vapply(dependencies, `[[`, character(1), "name")
}


# Validation --------------------

test_that("register_extension - name must be a single non-empty string", {
    with_empty_registry({
        dependency <- make_dependency("ext")
        msg        <- "'name' must be a single non-empty string"
        expect_error(register_extension(NULL,             dependency = dependency), msg)
        expect_error(register_extension("",               dependency = dependency), msg)
        expect_error(register_extension("  ",             dependency = dependency), msg)
        expect_error(register_extension(NA_character_,    dependency = dependency), msg)
        expect_error(register_extension(c("ext", "ext2"), dependency = dependency), msg)
        expect_error(register_extension(1,                dependency = dependency), msg)
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - needs a dependency or legacy blocks", {
    with_empty_registry({
        expect_error(register_extension("ext"), "give at least one of 'dependency' and 'legacy_blocks'")
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - dependency must be an html dependency", {
    with_empty_registry({
        msg <- "'dependency' must be NULL or one htmltools::htmlDependency\\(\\)"
        expect_error(register_extension("ext", dependency = "ext.js"), msg)
        expect_error(register_extension("ext", dependency = list(make_dependency("ext"))), msg)
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - dependency can't be named periscope2", {
    with_empty_registry({
        expect_error(register_extension("ext", dependency = make_dependency("periscope2")),
                     "the dependency name 'periscope2' is used by periscope2 itself")
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - dependency name can't be used by another extension", {
    with_empty_registry({
        register_extension("ext1", dependency = make_dependency("shared"))
        expect_error(register_extension("ext2", dependency = make_dependency("shared")),
                     "the dependency name 'shared' is already used by the extension 'ext1'")
        expect_named(.g_extensions$registry, "ext1")

        # the same extension can register it again
        expect_no_error(register_extension("ext1", dependency = make_dependency("shared")))
    })
})

test_that("register_extension - legacy blocks must be a non-empty list of entries", {
    with_empty_registry({
        expect_error(register_extension("ext", legacy_blocks = "start of block"),
                     "'legacy_blocks' must be NULL or a list of list\\(file, start, end\\) entries")
        expect_error(register_extension("ext", legacy_blocks = data.frame(file = "js", start = "a", end = "b")),
                     "'legacy_blocks' must be NULL or a list of list\\(file, start, end\\) entries")
        expect_error(register_extension("ext", legacy_blocks = list()),
                     "'legacy_blocks' must be NULL or a non-empty list")
        expect_error(register_extension("ext", legacy_blocks = make_legacy_block("js", "block")),
                     "Wrap a single entry in list\\(\\)")
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - each legacy block has exactly file, start and end", {
    with_empty_registry({
        msg <- "'legacy_blocks' entry 2 must be a list with exactly the elements 'file', 'start' and 'end'"
        good_block <- make_legacy_block("js", "block 1")
        expect_error(register_extension("ext", legacy_blocks = list(good_block, "start of block")), msg)
        expect_error(register_extension("ext", legacy_blocks = list(good_block, list("js", "a", "b"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(good_block, list(file = "js", start = "a"))),
                     msg)
        expect_error(register_extension("ext",
                                        legacy_blocks = list(good_block,
                                                             c(make_legacy_block("js", "block 2"), extra = "x"))),
                     msg)
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - legacy block file must be js or css", {
    with_empty_registry({
        msg <- "'legacy_blocks' entry 1: 'file' must be \"js\" or \"css\""
        expect_error(register_extension("ext", legacy_blocks = list(make_legacy_block("html", "block"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(make_legacy_block("JS", "block"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(make_legacy_block(NA_character_, "block"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(make_legacy_block(c("js", "css"), "block"))), msg)
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - legacy block start and end are different non-empty strings", {
    with_empty_registry({
        msg <- "'legacy_blocks' entry 1: 'start' and 'end' must each be a single non-empty string"
        expect_error(register_extension("ext", legacy_blocks = list(list(file = "js", start = "", end = "b"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(list(file = "js", start = "a", end = " "))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(list(file = "js", start = NA, end = "b"))), msg)
        expect_error(register_extension("ext", legacy_blocks = list(list(file = "js", start = c("a", "b"), end = "b"))),
                     msg)
        expect_error(register_extension("ext", legacy_blocks = list(list(file = "js", start = "a", end = "a"))),
                     "'legacy_blocks' entry 1: 'start' and 'end' must be different")
        expect_length(.g_extensions$registry, 0)
    })
})

test_that("register_extension - legacy blocks can't repeat", {
    with_empty_registry({
        expect_error(register_extension("ext", legacy_blocks = list(make_legacy_block("js", "block"),
                                                                    make_legacy_block("js", "block"))),
                     "'legacy_blocks' entry 2 repeats an earlier entry")
        expect_length(.g_extensions$registry, 0)

        # the same markers in the other file are a different block
        expect_no_error(register_extension("ext", legacy_blocks = list(make_legacy_block("js",  "block"),
                                                                       make_legacy_block("css", "block"))))
    })
})


# Registry --------------------

test_that("register_extension - returns the registration invisibly", {
    with_empty_registry({
        dependency    <- make_dependency("ext")
        legacy_blocks <- list(make_legacy_block("css", "variables"))
        result        <- expect_invisible(register_extension("ext",
                                                             dependency    = dependency,
                                                             legacy_blocks = legacy_blocks))
        expect_identical(result, list(name          = "ext",
                                      dependency    = dependency,
                                      legacy_blocks = legacy_blocks))
    })
})

test_that("register_extension - registering a name again replaces it in its place", {
    with_empty_registry({
        register_extension("ext1", dependency = make_dependency("dep1"))
        register_extension("ext2", dependency = make_dependency("dep2"))
        register_extension("ext3", dependency = make_dependency("dep3"))
        register_extension("ext1", dependency = make_dependency("dep1_new"))

        expect_named(.g_extensions$registry, c("ext1", "ext2", "ext3"))
        expect_identical(dependency_names(.extension_dependencies()), c("dep1_new", "dep2", "dep3"))
    })
})

test_that("extension dependencies - in registration order, skipping extensions without one", {
    with_empty_registry({
        expect_identical(.extension_dependencies(), list())

        register_extension("ext1", dependency    = make_dependency("dep1"))
        register_extension("ext2", legacy_blocks = list(make_legacy_block("js", "ext2")))
        register_extension("ext3", dependency    = make_dependency("dep3"))

        expect_identical(dependency_names(.extension_dependencies()), c("dep1", "dep3"))
    })
})

test_that("extension legacy blocks - one row per block, in registration order", {
    with_empty_registry({
        empty <- .extension_legacy_blocks()
        expect_s3_class(empty, "data.frame")
        expect_named(empty, c("extension", "file", "start", "end"))
        expect_equal(NROW(empty), 0)

        # several blocks in both files, inside or outside the periscope2 section
        register_extension("ext1",
                           dependency    = make_dependency("dep1"),
                           legacy_blocks = list(make_legacy_block("css", "ext1 variables"),
                                                make_legacy_block("js",  "ext1 sidebar"),
                                                make_legacy_block("css", "ext1 buttons")))
        register_extension("ext2", dependency    = make_dependency("dep2"))
        register_extension("ext3", legacy_blocks = list(make_legacy_block("js", "ext3")))

        expect_identical(.extension_legacy_blocks(),
                         data.frame(extension = c("ext1", "ext1", "ext1", "ext3"),
                                    file      = c("css", "js", "css", "js"),
                                    start     = c("start of ext1 variables", "start of ext1 sidebar",
                                                  "start of ext1 buttons", "start of ext3"),
                                    end       = c("end of ext1 variables", "end of ext1 sidebar",
                                                  "end of ext1 buttons", "end of ext3")))
    })
})

test_that("extension legacy blocks - registering a name again replaces its blocks", {
    with_empty_registry({
        register_extension("ext1", legacy_blocks = list(make_legacy_block("js", "old 1"),
                                                        make_legacy_block("js", "old 2")))
        register_extension("ext2", legacy_blocks = list(make_legacy_block("css", "ext2")))
        register_extension("ext1", legacy_blocks = list(make_legacy_block("css", "new")))

        blocks <- .extension_legacy_blocks()
        expect_identical(blocks$extension, c("ext1", "ext2"))
        expect_identical(blocks$start,     c("start of new", "start of ext2"))
    })
})

test_that(".reset_extensions - empties the registry", {
    with_empty_registry({
        register_extension("ext1", dependency = make_dependency("dep1"))
        .reset_extensions()
        expect_length(.g_extensions$registry, 0)
        expect_identical(.extension_dependencies(), list())
        expect_equal(NROW(.extension_legacy_blocks()), 0)
    })
})


# Dashboard --------------------

test_that("create_application_dashboard - loads periscope2, then extensions in registration order", {
    with_empty_registry({
        with_dashboard_ui({
            register_extension("ext1", dependency    = make_dependency("dep1"))
            register_extension("ext2", legacy_blocks = list(make_legacy_block("js", "ext2")))
            register_extension("ext3", dependency    = make_dependency("dep3"))

            dependencies <- dependency_names(htmltools::renderTags(create_application_dashboard())$dependencies)

            expect_identical(tail(dependencies, 3), c("periscope2", "dep1", "dep3"))
            expect_identical(sum(dependencies == "periscope2"), 1L)
        })
    })
})

test_that("create_application_dashboard - loads periscope2 last when no extension is registered", {
    with_empty_registry({
        with_dashboard_ui({
            dependencies <- dependency_names(htmltools::renderTags(create_application_dashboard())$dependencies)
            expect_identical(tail(dependencies, 1), "periscope2")
        })
    })
})
