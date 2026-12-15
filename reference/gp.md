# Evaluate a GP expression

Evaluates one GP expression in a gp session and keeps the result there
as a PARI object. Print it to see it as gp shows it; convert it with
[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md),
[`as.integer()`](https://rdrr.io/r/base/integer.html),
[`as.numeric()`](https://rdrr.io/r/base/numeric.html),
[`as.character()`](https://rdrr.io/r/base/character.html) and the other
`as.*` methods.

## Usage

``` r
gp(expr, session = gp_default())
```

## Arguments

- expr:

  A GP expression, as a string.

- session:

  A `gp_session`; by default
  [`gp_default()`](https://mathopentools.github.io/RPari/reference/gp_default.md).

## Value

A `pari` object.

## See also

[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md) to
send R values to PARI,
[`gp_run()`](https://mathopentools.github.io/RPari/reference/gp_run.md)
for statements.

## Examples

``` r
if (gp_available()) {
  f <- gp("factor(2^64 + 1)")
  f
  as_r(f)
}
#>              [,1] [,2]
#> [1,] 2.741770e+05    1
#> [2,] 6.728042e+13    1
```
