# Convert R values to PARI

Sends an R value to gp: numbers, `gmp` big integers and fractions,
complex numbers, logical values, vectors (as GP row vectors), matrices
and lists. A character string is taken as GP code, so `pari("x^2 + 1")`
is a polynomial; use
[`gp_string()`](https://mathopentools.github.io/RPari/reference/gp_string.md)
for a GP string.

## Usage

``` r
pari(x, session = gp_default())
```

## Arguments

- x:

  An R value.

- session:

  A `gp_session`.

## Value

A `pari` object.

## Examples

``` r
if (gp_available()) {
  pari(c(1, 2, 3))
  pari(matrix(1:4, 2))
  pari(2)^100
}
#> 1267650600228229401496703205376
```
