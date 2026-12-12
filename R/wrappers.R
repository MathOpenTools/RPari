# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (c) 2026 Enrique Pérez Herrero

#' Number theory functions of PARI/GP
#'
#' Thin wrappers around the PARI/GP functions of the same name without the
#' `pari_` prefix. Arguments are converted with the same rules as
#' [pari_call()]: numbers, `gmp` big integers and rationals, `pari` objects,
#' and character strings, which are taken as GP code. `NULL` optional
#' arguments are left out, so GP uses its own defaults.
#'
#' @param x,y,n,k Arguments of the GP function (see the GP manual).
#' @param lim For `pari_factor()`, the trial division bound.
#' @param flag GP `flag` argument.
#' @param v For `pari_polcyclo()`, the variable name (default `"x"`).
#' @param session A [gp_session()]; the default session if missing.
#' @return A `pari` object; use [as_r()] to convert it. The predicates
#'   (`pari_isprime()`, `pari_ispseudoprime()`, `pari_issquarefree()`)
#'   return an R logical.
#' @references The PARI Group (2024). *PARI/GP version 2.17*, Univ.
#'   Bordeaux. <https://pari.math.u-bordeaux.fr/>
#' @name pari_wrappers
#' @examples
#' if (gp_available()) {
#'   pari_factor("2^64 + 1") # GP code: exact, beyond doubles
#'   pari_isprime("2^61 - 1")
#'   as_r(pari_eulerphi(1000))
#'   pari_polcyclo(12)
#' }
NULL

pari_pred <- function(fun, ..., session) {
  as.logical(as_r(pari_call(fun, ..., session = session)))
}

#' @rdname pari_wrappers
#' @export
pari_factor <- function(x, lim = NULL, session = gp_default()) {
  pari_call("factor", x, lim, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_isprime <- function(x, session = gp_default()) {
  pari_pred("isprime", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_ispseudoprime <- function(x, k = NULL, session = gp_default()) {
  pari_pred("ispseudoprime", x, k, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_issquarefree <- function(x, session = gp_default()) {
  pari_pred("issquarefree", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_nextprime <- function(x, session = gp_default()) {
  pari_call("nextprime", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_precprime <- function(x, session = gp_default()) {
  pari_call("precprime", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_prime <- function(n, session = gp_default()) {
  pari_call("prime", n, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_primes <- function(n, session = gp_default()) {
  pari_call("primes", n, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_primepi <- function(x, session = gp_default()) {
  pari_call("primepi", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_eulerphi <- function(x, session = gp_default()) {
  pari_call("eulerphi", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_sigma <- function(x, k = NULL, session = gp_default()) {
  pari_call("sigma", x, k, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_numdiv <- function(x, session = gp_default()) {
  pari_call("numdiv", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_moebius <- function(x, session = gp_default()) {
  pari_call("moebius", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_omega <- function(x, session = gp_default()) {
  pari_call("omega", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_bigomega <- function(x, session = gp_default()) {
  pari_call("bigomega", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_divisors <- function(x, session = gp_default()) {
  pari_call("divisors", x, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_core <- function(n, flag = NULL, session = gp_default()) {
  pari_call("core", n, flag, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_gcd <- function(x, y = NULL, session = gp_default()) {
  pari_call("gcd", x, y, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_lcm <- function(x, y = NULL, session = gp_default()) {
  pari_call("lcm", x, y, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_binomial <- function(n, k = NULL, session = gp_default()) {
  pari_call("binomial", n, k, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_fibonacci <- function(n, session = gp_default()) {
  pari_call("fibonacci", n, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_bernfrac <- function(n, session = gp_default()) {
  pari_call("bernfrac", n, session = session)
}

#' @rdname pari_wrappers
#' @export
pari_polcyclo <- function(n, v = NULL, session = gp_default()) {
  pari_call("polcyclo", n, v, session = session)
}
