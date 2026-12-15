# PARI objects

A `pari` object is a reference to a value that lives in a gp session,
like the `Gen` objects of the Python package cypari2. It is created by
[`gp()`](https://mathopentools.github.io/RPari/reference/gp.md),
[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md),
[`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md)
and the [pari
wrappers](https://mathopentools.github.io/RPari/reference/pari_wrappers.md),
and stays exact: integers of any size, fractions, polynomials, `Mod`
values, series, number fields… Only
[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md) and
the `as.*` methods bring a copy back to R.

## Methods

- Printing:

  [`print()`](https://rdrr.io/r/base/print.html),
  [`format()`](https://rdrr.io/r/base/format.html) and
  [`as.character()`](https://rdrr.io/r/base/character.html) show the
  value as gp prints it.

- Arithmetic:

  `+`, `-`, `*`, `/`, `^`, `%%` (GP `%`) and `%/%` (GP `\`) run in gp
  and return `pari` objects. The other operand can be a `pari` object or
  any value that
  [`pari()`](https://mathopentools.github.io/RPari/reference/pari.md)
  accepts.

- Comparison and logic:

  `==`, `!=`, `<`, `>`, `<=`, `>=`, `&`, `|` and `!` return an R
  logical.

- Math functions:

  [`abs()`](https://rdrr.io/r/base/MathFun.html),
  [`sign()`](https://rdrr.io/r/base/sign.html),
  [`sqrt()`](https://rdrr.io/r/base/MathFun.html),
  [`floor()`](https://rdrr.io/r/base/Round.html),
  [`ceiling()`](https://rdrr.io/r/base/Round.html),
  [`trunc()`](https://rdrr.io/r/base/Round.html),
  [`round()`](https://rdrr.io/r/base/Round.html),
  [`exp()`](https://rdrr.io/r/base/Log.html),
  [`log()`](https://rdrr.io/r/base/Log.html), trigonometric and
  hyperbolic functions,
  [`gamma()`](https://rdrr.io/r/base/Special.html),
  [`lgamma()`](https://rdrr.io/r/base/Special.html) and
  [`digamma()`](https://rdrr.io/r/base/Special.html) call the GP
  function of the same meaning. Other functions are reached with
  [`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md).

- Indexing:

  `x[i]` and `x[i, j]` take one component with GP's 1-based positions;
  [`pari_length()`](https://mathopentools.github.io/RPari/reference/pari_length.md)
  is GP's `#x`.

- Conversion:

  [`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md),
  [`as.integer()`](https://rdrr.io/r/base/integer.html),
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html),
  [`as.logical()`](https://rdrr.io/r/base/logical.html),
  [`as.complex()`](https://rdrr.io/r/base/complex.html),
  [`as.character()`](https://rdrr.io/r/base/character.html),
  [`as.vector()`](https://rdrr.io/r/base/vector.html),
  [`as.list()`](https://rdrr.io/r/base/list.html) and
  [`as.matrix()`](https://rdrr.io/r/base/matrix.html).

## Lifetime

Each object is a gp variable (`rpari_1`, `rpari_2`…). When R's garbage
collector drops the object, the variable is freed at the next call to
the same session. Objects of a stopped session cannot be used, and
objects of two sessions cannot be combined.

## Examples

``` r
if (gp_available()) {
  a <- pari(10)
  a / 4
  a^30 %% 1009
  sqrt(pari(2))
  a > 3
  v <- gp("primes(10)")
  v[4]
  pari_length(v)
}
#> [1] 10
```
