# SPDX-License-Identifier: GPL-2.0-or-later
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
#' The names of the functions of the gp library, as gp's help lists them
#' (`?1` to `?17`), optionally restricted to some sections.
#'
#' @param section `NULL` for every function, or section numbers: 1
#'   programming, 3 conversions, 4 combinatorics, 5 number theory, 6
#'   polynomials and series, 7 linear algebra, 8 transcendental functions,
#'   9 sums and integrals, 10 number fields, 11 algebras, 12 elliptic
#'   curves, 13 L-functions, 14 hypergeometric motives, 15 modular forms,
#'   16 modular symbols, 17 graphics.
#' @return A sorted character vector.
#' @export
#' @examples
#' if (gp_available()) {
#'   length(pari_functions())
#'   head(pari_functions(section = 12))
#' }
pari_functions <- function(section = NULL) {
  if (is.null(.rpari$functions)) {
    secs <- c(1L, 3:17)
    lists <- lapply(secs, gp_section)
    names(lists) <- secs
    .rpari$functions <- lists
  }
  lists <- .rpari$functions
  if (!is.null(section)) {
    lists <- lists[intersect(as.character(section), names(lists))]
  }
  sort(unique(unlist(lists, use.names = FALSE)))
}

# gp drops the rest of its input after listing a help section (?n), so
# each section is asked of a short-lived gp of its own.
gp_section <- function(i) {
  words <- unlist(strsplit(trimws(gp_section_text(i)), "[[:space:]]+"))
  words[grepl("^[A-Za-z_][A-Za-z0-9_]*$", words)]
}

gp_section_text <- function(i) {
  input <- tempfile()
  on.exit(unlink(input))
  writeLines(c(sprintf("?%d", i), "\\q"), input)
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
