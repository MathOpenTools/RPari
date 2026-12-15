# Call a PARI/GP function

Calls the GP function `fun` with the arguments converted by
[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md).

## Usage

``` r
pari_call(fun, ..., session = gp_default())
```

## Arguments

- fun:

  Name of a GP function, such as `"eulerphi"`.

- ...:

  Arguments, in the order GP expects them.

- session:

  A `gp_session`.

## Value

A `pari` object.

## Examples

``` r
if (gp_available()) {
  pari_call("eulerphi", 2^10)
  pari_call("binomial", 50, 25)
}
#> 126410606437752
```
