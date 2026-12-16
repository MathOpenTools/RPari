# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

#' Every GP function, by name
#'
#' `P` gives access to every GP function as an R function: `P$factor(x)`
#' is `pari_call("factor", x)`, and so on for the whole GP library, like
#' `pari.factor(x)` in the Python package cypari2. Arguments follow the
#' rules of [pari()]; the result is a `pari` object. Pass `session = ` to
#' use a session other than the default one.
#'
#' In RStudio and other editors, typing `P$` completes the names of the
#' GP functions. [pari_functions()] lists them and [pari_help()] shows the
#' help of one.
#'
#' @format An object of class `pari_namespace`.
#' @seealso [pari_call()], [pari_functions()], [pari_help()]
#' @export
#' @examples
#' if (gp_available()) {
#'   P$factor("2^64 + 1")
#'   P$znprimroot(23)
#'   E <- P$ellinit(c(0, 0, 1, -1, 0))
#'   P$ellanalyticrank(E)
#'   f <- P$eulerphi
#'   f(1000)
#' }
P <- structure(list(), class = "pari_namespace") # nolint: object_name_linter.

#' @export
`$.pari_namespace` <- function(x, name) {
  pari_function(name)
}

#' @export
`[[.pari_namespace` <- function(x, i, ...) {
  pari_function(i)
}

pari_function <- function(name) {
  ok <- is.character(name) && length(name) == 1L &&
    grepl("^[A-Za-z_][A-Za-z0-9_]*$", name)
  if (!ok) {
    stop("not a GP function name: ", format(name), call. = FALSE)
  }
  f <- function(..., session = gp_default()) {
    pari_call(name, ..., session = session)
  }
  attr(f, "gp_name") <- name
  class(f) <- c("pari_function", "function")
  f
}

#' @export
print.pari_function <- function(x, ...) {
  cat("<GP function ", attr(x, "gp_name"), ">\n", sep = "")
  if (gp_available()) {
    print(pari_help(attr(x, "gp_name")))
  }
  invisible(x)
}

#' @export
print.pari_namespace <- function(x, ...) {
  cat(
    "<GP functions> use P$name(...) for any GP function,",
    "e.g. P$factor(360);\n  pari_functions() lists them,",
    "pari_help(\"name\") explains one.\n"
  )
  invisible(x)
}

#' @importFrom utils .DollarNames
#' @exportS3Method utils::.DollarNames
.DollarNames.pari_namespace <- function(x, pattern = "") {
  if (!gp_available()) {
    return(character())
  }
  funs <- tryCatch(pari_functions(), error = function(e) character())
  grep(pattern, funs, value = TRUE)
}

#' List the GP functions
#'
#' `pari_sections()` lists the sections of gp's help (`?`), whose numbers
#' change between PARI versions; `pari_functions()` lists the functions of
#' the gp library, all of them or those of some sections.
#'
#' @param section `NULL` for every function, or section numbers or
#'   titles from `pari_sections()`. Titles match without regard to case,
#'   so `"elliptic"` selects the elliptic curve functions.
#' @return `pari_functions()`: a sorted character vector.
#'   `pari_sections()`: a data frame with the `number` and `title` of each
#'   section that lists functions.
#' @export
#' @examples
#' if (gp_available()) {
#'   pari_sections()
#'   length(pari_functions())
#'   head(pari_functions(section = "elliptic"))
#' }
pari_functions <- function(section = NULL) {
  lists <- gp_function_lists()
  secs <- pari_sections()
  if (!is.null(section)) {
    keep <- if (is.numeric(section)) {
      secs$number %in% section
    } else {
      Reduce(`|`, lapply(section, function(p) {
        grepl(p, secs$title, ignore.case = TRUE)
      }), FALSE)
    }
    lists <- lists[as.character(secs$number[keep])]
  }
  sort(unique(unlist(lists, use.names = FALSE)))
}

#' @rdname pari_functions
#' @export
pari_sections <- function() {
  check_function_cache()
  if (is.null(.rpari$sections)) {
    # PARI <= 2.17 lists the sections with ?, later versions with ? *.
    for (query in c("?", "? *")) {
      out <- strsplit(gp_help_text(query), "\n")[[1]]
      pat <- "^\\s*([0-9]+):\\s*(.*\\S)\\s*$"
      hit <- regmatches(out, regexec(pat, out))
      hit <- hit[lengths(hit) == 3L]
      if (length(hit)) break
    }
    secs <- data.frame(
      number = as.integer(vapply(hit, `[`, "", 2L)),
      title = vapply(hit, `[`, "", 3L)
    )
    # Not lists of library functions: user functions, operators, people.
    skip <- grepl("user-defined|OPERATORS|community", secs$title)
    secs <- secs[!skip, , drop = FALSE]
    rownames(secs) <- NULL
    .rpari$sections <- secs
  }
  .rpari$sections
}

# The lists of sections and functions belong to one gp: another program
# (option rpari.gp) or a new version of it (its file changes) clears them.
check_function_cache <- function() {
  path <- gp_path()
  key <- paste(path, if (nzchar(path)) file.mtime(path))
  if (!identical(.rpari$functions_key, key)) {
    .rpari$sections <- NULL
    .rpari$functions <- NULL
    .rpari$functions_key <- key
  }
  invisible(key)
}

gp_function_lists <- function() {
  check_function_cache()
  if (is.null(.rpari$functions)) {
    secs <- pari_sections()$number
    lists <- lapply(secs, function(i) {
      words <- strsplit(trimws(gp_help_text(sprintf("?%d", i))), "\\s+")
      words <- unlist(words)
      words[grepl("^[A-Za-z_][A-Za-z0-9_]*$", words)]
    })
    names(lists) <- secs
    .rpari$functions <- lists
  }
  .rpari$functions
}

# gp drops the rest of its input after listing a help section (?n), so
# each help page is asked of a short-lived gp of its own.
gp_help_text <- function(query) {
  input <- tempfile()
  on.exit(unlink(input))
  writeLines(c(query, "\\q"), input)
  res <- processx::run(
    gp_path(), c("-q", "-f", "-D", "colors=no", "-D", "readline=0"),
    stdin = input, stderr_to_stdout = TRUE, error_on_status = FALSE,
    timeout = 30, env = c("current", TERM = "dumb", PAGER = "cat")
  )
  res$stdout
}

#' Help on a GP function
#'
#' gp's short help (`?name`) for a function or a member function.
#'
#' @param fun The name of a GP function, such as `"factor"`.
#' @param session A [gp_session()].
#' @return The help text, as an object that prints as text.
#' @export
#' @examples
#' if (gp_available()) pari_help("eulerphi")
pari_help <- function(fun, session = gp_default()) {
  stopifnot(is.character(fun), length(fun) == 1L)
  if (!grepl("^[A-Za-z_][A-Za-z0-9_]*$", fun)) {
    stop("not a GP function name: ", fun, call. = FALSE)
  }
  out <- gp_lines(session, paste0("?", fun))
  text <- sub("[[:space:]]+$", "", paste(out, collapse = "\n"))
  structure(text, class = "pari_help")
}

#' @export
print.pari_help <- function(x, ...) {
  cat(x, "\n", sep = "")
  invisible(x)
}
