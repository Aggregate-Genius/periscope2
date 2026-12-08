# EXTENSION REGISTRY -----------------------------------------
# -- Packages that build on periscope2 register their own   --
# -- JavaScript and CSS, and the blocks their earlier       --
# -- versions put in apps' custom.js and custom.css         --

# The registry of extensions.
# .g_extensions$registry is a list named by extension name, in registration order, with one entry per extension:
# list(name, dependency, legacy_blocks), as register_extension() stores it.
# Assigning to a name that is already in the list keeps its position,
# so registering an extension again keeps its place in the load order.
.g_extensions          <- new.env(parent = emptyenv())
.g_extensions$registry <- list()


#' Register a periscope2 extension
#'
#' Registers a package that builds on periscope2, so that apps that load the extension also load its own
#' JavaScript and CSS, and so that apps still holding code from the extension's earlier versions can be found.
#'
#' @param name          Name of the extension, usually the extension's package name. Registering the same name
#'                      again replaces the earlier registration and keeps its place in the load order.
#' @param dependency    \code{NULL}, or one \code{htmltools::htmlDependency()} with the extension's JavaScript and CSS.
#'                      Its name must not be "periscope2", nor the dependency name of another registered extension,
#'                      because htmltools keeps only one dependency per name.
#' @param legacy_blocks \code{NULL}, or a list with one entry per block of code that the extension's earlier
#'                      versions put in apps' \code{custom.js} or \code{custom.css}, for migrating those apps.
#'                      Each entry is \code{list(file = "js" or "css", start = "start marker", end = "end marker")},
#'                      where \code{start} and \code{end} are the different texts that start and end the block.
#'                      An extension can register any number of blocks, in either file, inside or outside the
#'                      periscope2 section.
#'
#' @details At least one of \code{dependency} and \code{legacy_blocks} must be given.
#'
#' @return The registration, invisibly: a list with \code{name}, \code{dependency} and \code{legacy_blocks}.
#'
#' @section Load order:
#' In the page, periscope2's own files come first, then the registered extensions' files in the order the
#' extensions were registered, then the app's own \code{custom.css} and \code{custom.js}.
#'
#' For CSS, that order decides which rule wins: app CSS overrides extension CSS, which overrides periscope2's CSS.
#'
#' For JavaScript, the order the scripts run in depends on their type. periscope2's JavaScript is an ES module,
#' and modules run after the page is parsed, in the order they appear in the page. Give the extension's script
#' \code{type = "module"} so it runs after periscope2's JavaScript. A classic script runs as soon as it is
#' parsed, so the app's \code{custom.js}, and an extension script without \code{type = "module"}, run before
#' periscope2's JavaScript.
#'
#' @section Legacy blocks:
#' Before 'periscope2' 0.5.0, apps held the package JavaScript and CSS in their own \code{custom.js} and
#' \code{custom.css}, and extensions could add blocks of their own. The registered legacy blocks let periscope2
#' find the extension's old blocks in an app, so the app's developer can be told to remove them.
#'
#' @section Usage:
#' Call this function from the extension package's \code{.onLoad()} function.
#'
#' @examples
#' if (interactive()) {
#'     # In the R/zzz.R file of a package called "myextension"
#'     .onLoad <- function(libname, pkgname) {
#'         periscope2::register_extension(
#'             name          = "myextension",
#'             dependency    = htmltools::htmlDependency(
#'                 name       = "myextension",
#'                 version    = as.character(utils::packageVersion("myextension")),
#'                 src        = "www",
#'                 package    = "myextension",
#'                 script     = list(src = "myextension.js", type = "module"),
#'                 stylesheet = "myextension.css"),
#'             legacy_blocks = list(
#'                 list(file  = "css",
#'                      start = "/* myextension variables start */",
#'                      end   = "/* myextension variables end */"),
#'                 list(file  = "js",
#'                      start = "// myextension start",
#'                      end   = "// myextension end")))
#'     }
#' }
#'
#' @export
register_extension <- function(name, dependency = NULL, legacy_blocks = NULL) {
    .check_extension_name(name)
    if (is.null(dependency) && is.null(legacy_blocks)) {
        stop("register_extension(): give at least one of 'dependency' and 'legacy_blocks'", call. = FALSE)
    }
    .check_extension_dependency(dependency, name)
    .check_extension_legacy_blocks(legacy_blocks)

    entry <- list(name          = name,
                  dependency    = dependency,
                  legacy_blocks = legacy_blocks)
    .g_extensions$registry[[name]] <- entry
    invisible(entry)
}


# Validation --------------------

# TRUE when x is one string that is not NA and not empty or only white space
.is_single_string <- function(x) {
    is.character(x) && (length(x) == 1) && !is.na(x) && nzchar(trimws(x))
}

# Stops unless name is a single non-empty string
.check_extension_name <- function(name) {
    if (!.is_single_string(name)) {
        stop("register_extension(): 'name' must be a single non-empty string", call. = FALSE)
    }
}

#' .check_extension_dependency
#'   Check the dependency given to register_extension()
#'
#' Stops unless the dependency is NULL or one htmltools::htmlDependency() whose name is not "periscope2"
#' and is not the dependency name of another registered extension, because htmltools keeps only one
#' dependency per name.
#' The extension's own earlier registration is skipped, so registering it again with the same dependency
#' name is allowed.
#'
#' @param dependency - NULL or one htmltools::htmlDependency()
#' @param name       - string, the name of the extension being registered
#'
#' @return NULL, invisibly
#' @keywords internal
#' @noRd
.check_extension_dependency <- function(dependency, name) {
    if (is.null(dependency)) {
        return(invisible(NULL))
    }
    if (!inherits(dependency, "html_dependency")) {
        stop("register_extension(): 'dependency' must be NULL or one htmltools::htmlDependency()", call. = FALSE)
    }
    if (identical(dependency$name, "periscope2")) {
        stop("register_extension(): the dependency name 'periscope2' is used by periscope2 itself. ",
             "Give the extension's dependency another name", call. = FALSE)
    }
    for (other in .g_extensions$registry) {
        if (!identical(other$name, name) &&
            !is.null(other$dependency) &&
            identical(other$dependency$name, dependency$name)) {
            stop("register_extension(): the dependency name '", dependency$name, "' is already used by ",
                 "the extension '", other$name, "'", call. = FALSE)
        }
    }
    invisible(NULL)
}

#' .check_extension_legacy_blocks
#'   Check the legacy blocks given to register_extension()
#'
#' Stops unless legacy_blocks is NULL or a non-empty list of entries, each a list with exactly the elements
#' file ("js" or "css"), start and end (different non-empty strings), and no entry repeats another.
#' A single entry that is not wrapped in list() is refused with a message that says how to wrap it.
#' Entries are compared by a key that joins their fields with "\r", which cannot appear in a one-line marker.
#'
#' @param legacy_blocks - NULL or a list of list(file, start, end) entries
#'
#' @return NULL, invisibly
#' @keywords internal
#' @noRd
.check_extension_legacy_blocks <- function(legacy_blocks) {
    if (is.null(legacy_blocks)) {
        return(invisible(NULL))
    }
    if (!is.list(legacy_blocks) || inherits(legacy_blocks, "data.frame")) {
        stop("register_extension(): 'legacy_blocks' must be NULL or a list of list(file, start, end) entries",
             call. = FALSE)
    }
    if (any(c("file", "start", "end") %in% names(legacy_blocks))) {
        stop("register_extension(): 'legacy_blocks' must be a list of entries. ",
             "Wrap a single entry in list(): legacy_blocks = list(list(file = , start = , end = ))", call. = FALSE)
    }
    if (length(legacy_blocks) == 0) {
        stop("register_extension(): 'legacy_blocks' must be NULL or a non-empty list", call. = FALSE)
    }

    keys <- character(0)
    for (i in seq_along(legacy_blocks)) {
        entry <- legacy_blocks[[i]]
        where <- paste0("register_extension(): 'legacy_blocks' entry ", i)
        if (!is.list(entry) ||
            is.null(names(entry)) ||
            !setequal(names(entry), c("file", "start", "end")) ||
            (length(entry) != 3)) {
            stop(where, " must be a list with exactly the elements 'file', 'start' and 'end'", call. = FALSE)
        }
        if (!is.character(entry$file) ||
            (length(entry$file) != 1) ||
            is.na(entry$file) ||
            !(entry$file %in% c("js", "css"))) {
            stop(where, ": 'file' must be \"js\" or \"css\"", call. = FALSE)
        }
        if (!.is_single_string(entry$start) || !.is_single_string(entry$end)) {
            stop(where, ": 'start' and 'end' must each be a single non-empty string", call. = FALSE)
        }
        if (identical(entry$start, entry$end)) {
            stop(where, ": 'start' and 'end' must be different", call. = FALSE)
        }
        key <- paste(entry$file, entry$start, entry$end, sep = "\r")
        if (key %in% keys) {
            stop(where, " repeats an earlier entry", call. = FALSE)
        }
        keys <- c(keys, key)
    }
    invisible(NULL)
}


# Registry access (internal) --------------------

# registered dependencies, in registration order, for create_application_dashboard()
.extension_dependencies <- function() {
    deps <- lapply(.g_extensions$registry, `[[`, "dependency")
    unname(Filter(Negate(is.null), deps))
}

#' .extension_legacy_blocks
#'   Registered legacy blocks
#'
#' Lists the blocks that registered extensions' earlier versions put in apps' custom.js and custom.css.
#' It is for the 0.5.0 startup check, which finds old code in an app's custom.js and custom.css by its start
#' and end markers and warns once in the R console, pointing to the upgrade guide (vignette
#' "migrate_to_v0_5_0").
#' The check is not written yet, so only the tests call this function.
#'
#' @return a data.frame with one row per block, extensions in registration order and each extension's blocks
#'         in the order it gave them, and the character columns extension, file ("js" or "css"), start and end.
#'         With no blocks registered it has zero rows and the same columns.
#' @keywords internal
#' @noRd
.extension_legacy_blocks <- function() {
    rows <- lapply(.g_extensions$registry, function(entry) {
        lapply(entry$legacy_blocks, function(block) {
            data.frame(extension = entry$name,
                       file      = block$file,
                       start     = block$start,
                       end       = block$end,
                       stringsAsFactors = FALSE)
        })
    })
    rows <- unlist(rows, recursive = FALSE)
    if (length(rows) == 0) {
        return(data.frame(extension = character(0),
                          file      = character(0),
                          start     = character(0),
                          end       = character(0),
                          stringsAsFactors = FALSE))
    }
    result <- do.call(rbind, unname(rows))
    rownames(result) <- NULL
    result
}

# empties the registry (for tests)
.reset_extensions <- function() {
    .g_extensions$registry <- list()
    invisible(NULL)
}
