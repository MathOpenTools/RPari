# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
# From PARI to R. gp writes the value with rpari_ser() (inst/gp/rpari.gp)
# as one line of JSON: integers and fractions as decimal strings, every
# other text as character codes; here it becomes the closest R type.

#' Convert a PARI object to R
#'
#' | PARI | R |
#' | --- | --- |
#' | `t_INT` | integer; double up to 2^53; else [gmp::bigz] or character |
#' | `t_FRAC` | [gmp::bigq] (character without gmp) |
#' | `t_REAL` | double |
#' | `t_COMPLEX` | complex |
#' | `t_VEC`, `t_COL` | vector if all numbers of one type, else list |
#' | `t_MAT` | matrix (a list matrix when the entries are not numbers) |
#' | `t_STR` | character |
#' | other types (polynomials, `Mod`, series…) | character, as gp prints them |
#'
#' Integers among fractions count as fractions, in a [gmp::bigq] vector.
#' A number too large for a double becomes `Inf` or `-Inf`, with a warning.
#'
#' @param x A `pari` object.
#' @param bigint How to return integers: `"auto"` (as above), `"bigz"`
#'   (always [gmp::bigz]), `"double"` or `"character"`.
#' @param ... Unused.
#' @return An R value.
#' @export
#' @examples
#' if (gp_available()) {
#'   as_r(gp("[1, 2/3, 2^100, 1.5 + I]"))
#'   as_r(gp("[1, 2; 3, 4]"))
#' }
as_r <- function(x, ...) UseMethod("as_r")

#' @rdname as_r
#' @export
as_r.pari <- function(x, bigint = getOption("rpari.bigint", "auto"), ...) {
  bigint <- match.arg(bigint, c("auto", "bigz", "double", "character"))
  gp_value(pari_name(x), pari_session(x), bigint)
}

#' The value of a GP expression in R, in one round trip
#'
#' For a value R needs at once (predicates, comparisons, lengths): no
#' gp variable is kept.
#' @noRd
gp_value <- function(expr, session, bigint = "auto") {
  json <- gp_lines(session, sprintf("print(rpari_ser(%s));", expr))
  from_node(jsonlite::fromJSON(json[length(json)], simplifyVector = FALSE),
    bigint = bigint
  )
}

has_gmp <- function() requireNamespace("gmp", quietly = TRUE)

codes_text <- function(codes) {
  s <- rawToChar(as.raw(unlist(codes)))
  Encoding(s) <- "UTF-8"
  s
}

# PARI numbers are finite: an infinite double is one that did not fit.
warn_overflow <- function(x) {
  if (any(is.infinite(x))) {
    warning("a PARI number too large for an R double (about 1.8e308) ",
      "is returned as Inf or -Inf; keep it in PARI or use as.character()",
      call. = FALSE
    )
  }
  x
}

from_int <- function(v, bigint) {
  switch(bigint,
    character = v,
    double = warn_overflow(as.numeric(v)),
    bigz = if (has_gmp()) gmp::as.bigz(v) else v,
    auto = {
      n <- as.numeric(v)
      if (abs(n) <= .Machine$integer.max) {
        as.integer(v)
      } else if (abs(n) < 2^53) {
        n
      } else if (has_gmp()) {
        gmp::as.bigz(v)
      } else {
        v
      }
    }
  )
}

# Fractions, "a/b", and integers among them.
from_frac <- function(v, bigint) {
  if (bigint == "character" || (bigint != "double" && !has_gmp())) {
    return(v)
  }
  if (has_gmp()) {
    q <- gmp::as.bigq(v)
    return(if (bigint == "double") warn_overflow(as.numeric(q)) else q)
  }
  parts <- strsplit(v, "/", fixed = TRUE)
  warn_overflow(vapply(parts, function(p) {
    n <- as.numeric(p)
    if (length(n) == 2L) n[1L] / n[2L] else n
  }, 0))
}

from_node <- function(node, bigint) {
  switch(node$t,
    t_INT = from_int(node$v, bigint),
    t_FRAC = from_frac(node$v, bigint),
    t_REAL = as_real(node$v),
    t_COMPLEX = complex(
      real = as.numeric(from_node(node$re, "double")),
      imaginary = as.numeric(from_node(node$im, "double"))
    ),
    t_VEC = ,
    t_COL = entries(node, bigint),
    t_MAT = {
      e <- entries(node, bigint)
      if (inherits(e, "bigz")) {
        gmp::matrix.bigz(e, nrow = node$nrow, ncol = node$ncol)
      } else if (inherits(e, "bigq")) {
        gmp::matrix.bigq(e, nrow = node$nrow, ncol = node$ncol)
      } else {
        matrix(e, nrow = node$nrow, ncol = node$ncol)
      }
    },
    codes_text(node$s)
  )
}

as_real <- function(v) {
  warn_overflow(as.numeric(gsub(" ", "", v, fixed = TRUE)))
}

split_list <- function(s) strsplit(s, ",", fixed = TRUE)[[1L]]

#' The entries of a vector or matrix node
#'
#' Integers and reals come as one comma-separated string (rpari_flat()
#' in rpari.gp) and are converted in one step; other entries one by one.
#' @noRd
entries <- function(node, bigint) {
  if (!is.null(node$ints)) {
    return(ints_vector(split_list(node$ints), bigint))
  }
  if (!is.null(node$reals)) {
    return(as_real(split_list(node$reals)))
  }
  if (!is.null(node$fracs)) {
    return(from_frac(split_list(node$fracs), bigint))
  }
  simplify_entries(lapply(node$v, from_node, bigint = bigint))
}

#' Integers given as strings: the result of from_int() on each and
#' simplify_entries(), without a call per entry
#' @noRd
ints_vector <- function(v, bigint) {
  n <- abs(as.numeric(v))
  switch(bigint,
    character = v,
    double = warn_overflow(as.numeric(v)),
    bigz = if (has_gmp()) gmp::as.bigz(v) else v,
    auto = if (all(n <= .Machine$integer.max)) {
      as.integer(v)
    } else if (all(n < 2^53)) {
      as.numeric(v)
    } else if (has_gmp()) {
      gmp::as.bigz(v)
    } else {
      simplify_entries(lapply(v, from_int, bigint = "auto"))
    }
  )
}

#' One vector when every entry is a single number of the same kind
#' @noRd
simplify_entries <- function(e) {
  if (!length(e)) {
    return(list())
  }
  single <- all(lengths(e) == 1L)
  plain <- vapply(e, function(v) {
    is.numeric(v) && !inherits(v, c("bigz", "bigq"))
  }, TRUE)
  if (single && all(plain)) {
    return(unlist(e))
  }
  if (single && all(vapply(e, is.complex, TRUE))) {
    return(unlist(e))
  }
  big <- vapply(e, inherits, TRUE, what = "bigz")
  if (single && all(big | plain) && any(big)) {
    return(do.call(c, lapply(e, gmp::as.bigz)))
  }
  if (single && all(vapply(e, is.character, TRUE))) {
    return(unlist(e))
  }
  e
}

#' @export
as.integer.pari <- function(x, ...) as.integer(as_r(x, bigint = "double"))

#' @export
as.numeric.pari <- function(x, ...) as.numeric(as_r(x, bigint = "double"))

#' @export
as.double.pari <- as.numeric.pari

#' @export
as.logical.pari <- function(x, ...) as.logical(as_r(x, bigint = "double"))

#' @export
as.complex.pari <- function(x, ...) as.complex(as_r(x, bigint = "double"))

#' @export
as.list.pari <- function(x, ...) {
  v <- as_r(x, ...)
  if (is.list(v)) v else as.list(v)
}

#' @export
as.vector.pari <- function(x, mode = "any") as.vector(as_r(x), mode)

#' @export
as.matrix.pari <- function(x, ...) as.matrix(as_r(x, ...))
