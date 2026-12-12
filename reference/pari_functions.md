# List the GP functions

The names of the functions of the gp library, as gp's help lists them
(`?1` to `?17`), optionally restricted to some sections.

## Usage

``` r
pari_functions(section = NULL)
```

## Arguments

- section:

  `NULL` for every function, or section numbers: 1 programming, 3
  conversions, 4 combinatorics, 5 number theory, 6 polynomials and
  series, 7 linear algebra, 8 transcendental functions, 9 sums and
  integrals, 10 number fields, 11 algebras, 12 elliptic curves, 13
  L-functions, 14 hypergeometric motives, 15 modular forms, 16 modular
  symbols, 17 graphics.

## Value

A sorted character vector.

## Examples

``` r
if (gp_available()) {
  length(pari_functions())
  head(pari_functions(section = 12))
}
#> [1] "RETURN"    "ell2cover" "ellL1"     "elladd"    "ellak"     "ellan"    
```
