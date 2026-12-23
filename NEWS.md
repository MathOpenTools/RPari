# rpari (development version)

* The article on sessions explains how to use rpari with `parallel`: each
  process has its own session, `pari` objects do not travel between
  processes, and `random()` needs a seed in each one.
* Converting a number too large for an R double, such as `1e400`, still gives
  `Inf`, but now with a warning.
* Errors that do not come from GP have their own classes: `rpari_timeout`
  for a command past the timeout and `rpari_session_error` for a session
  that has stopped. `rpari_error` is still an error of GP.
* A `gp` that ends by itself, such as after `quit`, raises its error at
  once, not when the timeout is over.
* `as_r()` returns the vectors and matrices of fractions as one `bigq`, not
  as a list; integers among them become fractions. Without gmp they are
  text.
* The `double` value of a fraction with huge terms is right, not `NaN`.
* `bigz` and `bigq` matrices, and any matrix with one row, are sent to PARI
  as matrices, not as vectors.
* `pari_call()` and `P$name()` keep the place of the arguments after a
  `NULL`: `pari_call("vecsort", x, NULL, 4)` is now `vecsort(x, , 4)`. The
  `NULL` was dropped and the next argument took its place.
* REUSE 3.3: SPDX headers (GPL-2.0-or-later; MathOpenTools as
  organization, Enrique Pérez Herrero as copyright holder), `REUSE.toml`
  for the rest and the licence text in `LICENSES/`, left out of the
  package; `make lint` and CI run `reuse lint`. Nothing changes for users.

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
* Math functions on `pari` objects take `round(x, digits)` and
  `log(x, base)`; exact values stay exact and reals stay real.
* `pari(x, session = s)` checks that a `pari` object belongs to `s`.
* The lists of `pari_functions()` and `pari_sections()` are read again
  when the `gp` program or its version changes.
* Tested with PARI/GP 2.15, the oldest supported version, and later.
* A hex logo, in the README and the pkgdown site, with its favicons.
