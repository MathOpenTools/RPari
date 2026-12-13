# rpari (development version)

* A hex logo (`man/figures/logo.png`), in the README and the pkgdown
  site, with its favicons.

# rpari 0.1.0

* A persistent `gp` session (`gp_session()`, `gp_default()`, `gp_stop()`)
  with a timeout that interrupts long commands and `rpari_error`
  conditions for GP errors.
* `pari` objects that stay in `gp`, with arithmetic, comparisons, math
  functions and indexing; `gp()`, `pari()`, `pari_call()`, `gp_run()`.
* `as_r()` converts PARI values to R, with big integers and rationals as
  `gmp` `bigz` and `bigq`.
* Number theory wrappers: `pari_factor()`, `pari_isprime()`,
  `pari_eulerphi()`, `pari_polcyclo()` and 19 more.
* `P$name(...)` calls any of the ~1,200 GP functions by name, with
  completion of the names in RStudio; `pari_functions()` lists them,
  by the help sections of `pari_sections()`, and `pari_help()` shows gp's
  help.
* Windows: gp's `\r\n` line endings are read correctly. A timeout sends
  CTRL+BREAK, which may end gp there; the error then says that the
  session stopped, and the default session starts again on the next call.
