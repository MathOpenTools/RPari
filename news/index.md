# Changelog

## rpari (development version)

- `round(x, digits)` and `log(x, base)` use their second argument on
  `pari` objects; before, it was silently dropped. Exact values stay
  exact and reals stay real; other extra arguments are an error.
- `pari(x, session = s)` checks that a `pari` object belongs to `s`.
- The lists of
  [`pari_functions()`](https://oeistools.github.io/RPari/reference/pari_functions.md)
  and
  [`pari_sections()`](https://oeistools.github.io/RPari/reference/pari_functions.md)
  are read again when the `gp` program or its version changes.
- CI also checks the oldest supported PARI/GP, 2.15.
- A hex logo (`man/figures/logo.png`), in the README and the pkgdown
  site, with its favicons.

## rpari 0.1.0

- A persistent `gp` session
  ([`gp_session()`](https://oeistools.github.io/RPari/reference/gp_session.md),
  [`gp_default()`](https://oeistools.github.io/RPari/reference/gp_default.md),
  [`gp_stop()`](https://oeistools.github.io/RPari/reference/gp_stop.md))
  with a timeout that interrupts long commands and `rpari_error`
  conditions for GP errors.
- `pari` objects that stay in `gp`, with arithmetic, comparisons, math
  functions and indexing;
  [`gp()`](https://oeistools.github.io/RPari/reference/gp.md),
  [`pari()`](https://oeistools.github.io/RPari/reference/pari.md),
  [`pari_call()`](https://oeistools.github.io/RPari/reference/pari_call.md),
  [`gp_run()`](https://oeistools.github.io/RPari/reference/gp_run.md).
- [`as_r()`](https://oeistools.github.io/RPari/reference/as_r.md)
  converts PARI values to R, with big integers and rationals as `gmp`
  `bigz` and `bigq`.
- Number theory wrappers:
  [`pari_factor()`](https://oeistools.github.io/RPari/reference/pari_wrappers.md),
  [`pari_isprime()`](https://oeistools.github.io/RPari/reference/pari_wrappers.md),
  [`pari_eulerphi()`](https://oeistools.github.io/RPari/reference/pari_wrappers.md),
  [`pari_polcyclo()`](https://oeistools.github.io/RPari/reference/pari_wrappers.md)
  and 19 more.
- `P$name(...)` calls any of the ~1,200 GP functions by name, with
  completion of the names in RStudio;
  [`pari_functions()`](https://oeistools.github.io/RPari/reference/pari_functions.md)
  lists them, by the help sections of
  [`pari_sections()`](https://oeistools.github.io/RPari/reference/pari_functions.md),
  and
  [`pari_help()`](https://oeistools.github.io/RPari/reference/pari_help.md)
  shows gp’s help.
- Windows: gp’s `\r\n` line endings are read correctly. A timeout sends
  CTRL+BREAK, which may end gp there; the error then says that the
  session stopped, and the default session starts again on the next
  call.
