# A GP string literal

A GP string literal

## Usage

``` r
gp_string(x)
```

## Arguments

- x:

  A character string.

## Value

GP code for the string `x`, quoted and escaped, for use in
[`gp()`](https://mathopentools.github.io/RPari/reference/gp.md),
[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md) or
[`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md).

## Examples

``` r
gp_string("say \"hi\"")
#> [1] "\"say \\\"hi\\\"\""
```
