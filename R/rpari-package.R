# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

#' rpari: an interface to PARI/GP for number theory
#'
#' `rpari` drives a `gp` process (PARI/GP >= 2.15) from R. Objects stay in
#' `gp` as `pari` references, like the `Gen` objects of the Python package
#' cypari2, and are converted to R with [as_r()] only when asked.
#'
#' Start with [gp()], [pari()] and [pari_call()], or the
#' [number theory wrappers][pari_wrappers]. A default session starts on first
#' use ([gp_default()]); [gp_session()] starts independent ones.
#'
#' Options: `rpari.gp` (path to `gp`), `rpari.bigint` (default `bigint`
#' rule of [as_r()]).
#' @keywords internal
"_PACKAGE"

.onUnload <- function(libpath) {
  try(gp_stop(), silent = TRUE)
}
