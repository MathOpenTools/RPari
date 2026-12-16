# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

#' PARI objects
#'
#' A `pari` object is a reference to a value that lives in a gp session,
#' like the `Gen` objects of the Python package cypari2. It is created by
#' [gp()], [pari()], [pari_call()] and the [pari wrappers][pari_wrappers],
#' and stays exact: integers of any size, fractions, polynomials, `Mod`
#' values, series, number fields… Only [as_r()] and the `as.*` methods
#' bring a copy back to R.
#'
#' @section Methods:
#' \describe{
#'   \item{Printing}{`print()`, `format()` and `as.character()` show the
#'     value as gp prints it.}
#'   \item{Arithmetic}{`+`, `-`, `*`, `/`, `^`, `%%` (GP `%`) and `%/%`
#'     (GP `\`) run in gp and return `pari` objects. The other operand can
#'     be a `pari` object or any value that [pari()] accepts.}
#'   \item{Comparison and logic}{`==`, `!=`, `<`, `>`, `<=`, `>=`, `&`,
#'     `|` and `!` return an R logical.}
#'   \item{Math functions}{`abs()`, `sign()`, `sqrt()`, `floor()`,
#'     `ceiling()`, `trunc()`, `round()`, `exp()`, `log()`, trigonometric
#'     and hyperbolic functions, `gamma()`, `lgamma()` and `digamma()` call
#'     the GP function of the same meaning. Other functions are reached
#'     with [pari_call()].}
#'   \item{Indexing}{`x[i]` and `x[i, j]` take one component with GP's
#'     1-based positions; [pari_length()] is GP's `#x`.}
#'   \item{Conversion}{[as_r()], `as.integer()`, `as.numeric()`,
#'     `as.logical()`, `as.complex()`, `as.character()`, `as.vector()`,
#'     `as.list()` and `as.matrix()`.}
#' }
#'
#' @section Lifetime:
#' Each object is a gp variable (`rpari_1`, `rpari_2`…). When R's garbage
#' collector drops the object, the variable is freed at the next call to
#' the same session. Objects of a stopped session cannot be used, and
#' objects of two sessions cannot be combined.
#'
#' @name pari-class
#' @aliases pari-class Ops.pari Math.pari [.pari print.pari
#' @aliases format.pari as.character.pari
#' @examples
#' if (gp_available()) {
#'   a <- pari(10)
#'   a / 4
#'   a^30 %% 1009
#'   sqrt(pari(2))
#'   a > 3
#'   v <- gp("primes(10)")
#'   v[4]
#'   pari_length(v)
#' }
NULL
