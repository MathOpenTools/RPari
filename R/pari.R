# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
# PARI objects. A `pari` value is a reference to a gp variable
# (rpari_<n>) of one session, like a Gen of cypari2: operations run in
# gp without copying the value to R. When R garbage-collects the object,
# its variable is queued and set to 0 at the next command, so gp can
# reuse the memory.

#' Evaluate a GP expression
#'
#' Evaluates one GP expression in a gp session and keeps the result there
#' as a PARI object. Print it to see it as gp shows it; convert it with
#' [as_r()], [as.integer()], [as.numeric()], [as.character()] and the
#' other `as.*` methods.
#'
#' @param expr A GP expression, as a string.
#' @param session A `gp_session`; by default [gp_default()].
#' @return A `pari` object.
#' @seealso [pari()] to send R values to PARI, [gp_run()] for statements.
#' @export
#' @examples
#' if (gp_available()) {
#'   f <- gp("factor(2^64 + 1)")
#'   f
#'   as_r(f)
#' }
gp <- function(expr, session = gp_default()) {
  stopifnot(is.character(expr), length(expr) == 1L)
  expr <- sub("[;[:space:]]+$", "", expr)
  session$counter <- session$counter + 1L
  name <- paste0("rpari_", session$counter)
  line <- sprintf("%s = (%s);", name, expr)
  if (grepl("\n", expr, fixed = TRUE)) {
    if (grepl("[{}]", expr)) {
      stop(
        "a multi-line expression with braces cannot be wrapped; ",
        "define it with gp_run() and call it with gp()",
        call. = FALSE
      )
    }
    line <- paste0("{", line, "}")
  }
  gp_lines(session, line)
  new_pari(session, name)
}

new_pari <- function(session, name) {
  ref <- new.env(parent = emptyenv())
  ref$session <- session
  ref$name <- name
  ref$generation <- session$generation
  reg.finalizer(ref, pari_release)
  structure(list(ref = ref), class = "pari")
}

pari_release <- function(ref) {
  s <- ref$session
  if (gp_alive(s) && identical(s$generation, ref$generation)) {
    s$pending <- c(s$pending, ref$name)
  }
  invisible(NULL)
}

#' The gp variable of a PARI object, checked against a session
#' @noRd
pari_name <- function(x, session = NULL) {
  ref <- x$ref
  stale <- !identical(ref$session$generation, ref$generation)
  if (!gp_alive(ref$session) || stale) {
    stop("this PARI object belongs to a gp session that has stopped",
      call. = FALSE
    )
  }
  if (!is.null(session) && !identical(session, ref$session)) {
    stop("PARI objects from different gp sessions cannot be mixed",
      call. = FALSE
    )
  }
  ref$name
}

pari_session <- function(x) x$ref$session

#' Convert R values to PARI
#'
#' Sends an R value to gp: numbers, `gmp` big integers and fractions,
#' complex numbers, logical values, vectors (as GP row vectors), matrices
#' and lists. A character string is taken as GP code, so `pari("x^2 + 1")`
#' is a polynomial; use [gp_string()] for a GP string.
#'
#' @param x An R value.
#' @param session A `gp_session`.
#' @return A `pari` object.
#' @export
#' @examples
#' if (gp_available()) {
#'   pari(c(1, 2, 3))
#'   pari(matrix(1:4, 2))
#'   pari(2)^100
#' }
pari <- function(x, session = gp_default()) {
  if (inherits(x, "pari")) {
    # a session given explicitly must be the object's own
    if (!missing(session)) pari_name(x, session)
    return(x)
  }
  gp(to_gp(x, session), session)
}

#' A GP string literal
#'
#' @param x A character string.
#' @return GP code for the string `x`, quoted and escaped, for use in
#'   [gp()], [pari()] or [pari_call()].
#' @export
#' @examples
#' gp_string("say \"hi\"")
gp_string <- function(x) {
  stopifnot(is.character(x), length(x) == 1L)
  x <- gsub("\\", "\\\\", x, fixed = TRUE)
  paste0("\"", gsub("\"", "\\\"", x, fixed = TRUE), "\"")
}

#' Write an R value as GP code
#' @noRd
to_gp <- function(x, session = NULL) {
  if (inherits(x, "pari")) {
    return(pari_name(x, session))
  }
  if (inherits(x, c("bigz", "bigq"))) {
    s <- as.character(x)
    if (length(dim(x)) == 2L) {
      return(gp_matrix(s, nrow(x), ncol(x)))
    }
    return(if (length(s) == 1L) s else gp_vector(s))
  }
  if (is.null(x)) stop("NULL cannot be sent to PARI/GP", call. = FALSE)
  if (is.list(x)) {
    return(gp_vector(vapply(x, to_gp, "", session = session)))
  }
  if (is.character(x)) {
    return(if (length(x) == 1L) x else gp_vector(x))
  }
  if (anyNA(x)) stop("NA cannot be sent to PARI/GP", call. = FALSE)
  if (is.logical(x)) x <- as.integer(x)
  if (is.matrix(x)) {
    s <- if (length(x)) gp_scalar(as.vector(x)) else character()
    return(gp_matrix(s, nrow(x), ncol(x)))
  }
  s <- gp_scalar(x)
  if (length(s) == 1L && is.null(dim(x))) s else gp_vector(s)
}

gp_vector <- function(s) paste0("[", paste(s, collapse = ", "), "]")

# The entries `s` go by columns, as in R. In GP [a, b] is a vector: a
# matrix with one row needs Mat().
gp_matrix <- function(s, nrow, ncol) {
  if (!length(s)) {
    return(sprintf("matrix(%d, %d)", nrow, ncol))
  }
  rows <- apply(matrix(s, nrow, ncol), 1L, paste, collapse = ", ")
  code <- paste0("[", paste(rows, collapse = "; "), "]")
  if (nrow == 1L) sprintf("Mat(%s)", code) else code
}

gp_scalar <- function(x) {
  if (is.complex(x)) {
    return(paste0(
      "(", gp_scalar(Re(x)), ")+(", gp_scalar(Im(x)), ")*I"
    ))
  }
  if (is.integer(x)) {
    return(as.character(x))
  }
  if (is.double(x)) {
    if (any(!is.finite(x))) {
      stop("Inf and NaN cannot be sent to PARI/GP", call. = FALSE)
    }
    out <- sprintf("%.17g", x)
    whole <- x == trunc(x) & abs(x) < 2^53
    if (any(x == trunc(x) & !whole)) {
      warning(
        "a whole number beyond 2^53 is not exact in R and is sent as a ",
        "real; give it as GP code (\"2^64 + 1\") or as gmp::as.bigz()",
        call. = FALSE
      )
    }
    out[whole] <- sprintf("%.0f", x[whole])
    real <- !whole & !grepl("[.e]", out)
    out[real] <- paste0(out[real], ".")
    return(out)
  }
  stop("cannot send a value of class ", class(x)[1L], " to PARI/GP",
    call. = FALSE
  )
}

#' Call a PARI/GP function
#'
#' Calls the GP function `fun` with the arguments converted by [pari()].
#'
#' @param fun Name of a GP function, such as `"eulerphi"`.
#' @param ... Arguments, in the order GP expects them. `NULL` leaves out an
#'   optional one, which takes its default value in GP.
#' @param session A `gp_session`.
#' @return A `pari` object.
#' @export
#' @examples
#' if (gp_available()) {
#'   pari_call("eulerphi", 2^10)
#'   pari_call("binomial", 50, 25)
#'   # vecsort([3, 1, 2], , 4): the flag 4 sorts in decreasing order
#'   pari_call("vecsort", c(3, 1, 2), NULL, 4)
#' }
pari_call <- function(fun, ..., session = gp_default()) {
  stopifnot(
    is.character(fun), length(fun) == 1L,
    grepl("^[A-Za-z_][A-Za-z0-9_]*$", fun)
  )
  gp(call_code(fun, ..., session = session), session)
}

# A NULL leaves its place empty, so that the arguments after it keep
# theirs; at the end there is no need for the empty places.
call_code <- function(fun, ..., session) {
  args <- list(...)
  given <- which(!vapply(args, is.null, TRUE))
  args <- args[seq_len(max(given, 0L))]
  code <- vapply(args, function(arg) {
    if (is.null(arg)) "" else to_gp(arg, session = session)
  }, "")
  sprintf("%s(%s)", fun, paste(code, collapse = ", "))
}

#' @export
print.pari <- function(x, ...) {
  cat(gp_text(x), sep = "\n")
  invisible(x)
}

#' @export
format.pari <- function(x, ...) paste(gp_text(x), collapse = "\n")

#' @export
as.character.pari <- function(x, ...) format.pari(x)

gp_text <- function(x) {
  gp_lines(pari_session(x), sprintf("print(%s);", pari_name(x)))
}

#' @export
Ops.pari <- function(e1, e2) {
  ops <- c(
    "+" = "+", "-" = "-", "*" = "*", "/" = "/", "^" = "^", "%%" = "%",
    "%/%" = "\\", "==" = "==", "!=" = "!=", "<" = "<", ">" = ">",
    "<=" = "<=", ">=" = ">=", "&" = "&&", "|" = "||", "!" = "!"
  )
  generic <- .Generic # nolint: object_usage_linter.
  op <- ops[[generic]]
  session <- if (inherits(e1, "pari")) pari_session(e1) else pari_session(e2)
  expr <- if (missing(e2)) {
    sprintf("%s(%s)", op, to_gp(e1, session))
  } else {
    sprintf("(%s)%s(%s)", to_gp(e1, session), op, to_gp(e2, session))
  }
  logical_ops <- c("==", "!=", "<", ">", "<=", ">=", "&", "|", "!")
  if (generic %in% logical_ops) {
    as.logical(gp_value(expr, session, "double"))
  } else {
    gp(expr, session)
  }
}

#' @export
Math.pari <- function(x, ...) {
  funs <- c(
    abs = "abs", sign = "sign", sqrt = "sqrt", floor = "floor",
    ceiling = "ceil", trunc = "truncate", round = "round", exp = "exp",
    log = "log", cos = "cos", sin = "sin", tan = "tan", acos = "acos",
    asin = "asin", atan = "atan", cosh = "cosh", sinh = "sinh",
    tanh = "tanh", gamma = "gamma", lgamma = "lngamma", digamma = "psi"
  )
  generic <- .Generic # nolint: object_usage_linter.
  if (!generic %in% names(funs)) {
    stop(generic, "() is not available for PARI objects; use pari_call()",
      call. = FALSE
    )
  }
  session <- pari_session(x)
  extra <- list(...)
  if (length(extra)) {
    # the second argument of round() and log(): digits and base
    second <- unname(c(round = "digits", log = "base")[generic])
    given <- names(extra)
    if (is.null(given)) given <- ""
    if (is.na(second) || length(extra) > 1L || !given %in% c("", second)) {
      stop(generic, "(): only x is supported for PARI objects",
        if (!is.na(second)) paste0(" (and ", second, ")"),
        call. = FALSE
      )
    }
    return(math_second(generic, x, extra[[1L]], session))
  }
  pari_call(funs[[generic]], x, session = session)
}

# round(x, digits) and log(x, base), computed in gp: an exact x stays
# exact (round to a fraction), a real one stays real.
math_second <- function(generic, x, arg, session) {
  name <- pari_name(x, session)
  if (generic == "log") {
    return(gp(
      sprintf("log(%s)/log(%s)", name, to_gp(arg, session)), session
    ))
  }
  whole <- is.numeric(arg) && length(arg) == 1L && is.finite(arg) &&
    arg == round(arg)
  if (!whole) {
    stop("round(): digits must be a whole number", call. = FALSE)
  }
  d <- as.integer(arg)
  if (d == 0L) {
    return(pari_call("round", x, session = session))
  }
  gp(sprintf(
    paste0(
      "round(%1$s * 10^(%2$d)) / ",
      "if(type(%1$s) == \"t_REAL\", 10.^(%2$d), 10^(%2$d))"
    ),
    name, d
  ), session)
}

#' @export
`[.pari` <- function(x, i, j) {
  name <- pari_name(x)
  session <- pari_session(x)
  idx <- if (missing(j)) {
    to_gp(i, session)
  } else {
    paste(to_gp(i, session), to_gp(j, session), sep = ", ")
  }
  if (length(i) != 1L || (!missing(j) && length(j) != 1L)) {
    stop("index PARI objects with single positions", call. = FALSE)
  }
  gp(sprintf("%s[%s]", name, idx), session)
}

#' Number of components of a PARI object
#'
#' GP's `#x`: the length of a vector or string, the number of columns of
#' a matrix.
#'
#' @param x A `pari` object.
#' @return An integer.
#' @export
#' @examples
#' if (gp_available()) pari_length(gp("primes(10)"))
pari_length <- function(x) {
  gp_value(sprintf("#%s", pari_name(x)), pari_session(x))
}
