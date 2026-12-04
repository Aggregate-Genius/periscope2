# EXTENSION REGISTRY -----------------------------------------
# -- Packages that build on periscope2 register their own   --
# -- JavaScript and CSS, and the blocks their earlier       --
# -- versions put in apps' custom.js and custom.css         --

.extensions          <- new.env(parent = emptyenv())
.extensions$registry <- list()


#' Register a periscope2 extension
#'
#' Registers a package that builds on periscope2, so that every periscope2 app loads the extension's own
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
    .extensions$registry[[name]] <- entry
    invisible(entry)
}


# Validation --------------------

.is_single_string <- function(x) {
    is.character(x) && length(x) == 1 && !is.na(x) && nzchar(trimws(x))
}

.check_extension_name <- function(name) {
    if (!.is_single_string(name)) {
        stop("register_extension(): 'name' must be a single non-empty string", call. = FALSE)
    }
}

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
    for (other in .extensions$registry) {
        if (!identical(other$name, name) &&
            !is.null(other$dependency) &&
            identical(other$dependency$name, dependency$name)) {
            stop("register_extension(): the dependency name '", dependency$name, "' is already used by ",
                 "the extension '", other$name, "'", call. = FALSE)
        }
    }
    invisible(NULL)
}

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
        if (!is.list(entry) || is.null(names(entry)) ||
            !setequal(names(entry), c("file", "start", "end")) || length(entry) != 3) {
            stop(where, " must be a list with exactly the elements 'file', 'start' and 'end'", call. = FALSE)
        }
        if (!is.character(entry$file) || length(entry$file) != 1 || is.na(entry$file) ||
            !entry$file %in% c("js", "css")) {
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
    deps <- lapply(.extensions$registry, `[[`, "dependency")
    unname(Filter(Negate(is.null), deps))
}

# registered legacy blocks, one row per block, in registration order
.extension_legacy_blocks <- function() {
    rows <- lapply(.extensions$registry, function(entry) {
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
    .extensions$registry <- list()
    invisible(NULL)
}
