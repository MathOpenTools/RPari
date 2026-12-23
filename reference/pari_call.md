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

  Arguments, in the order GP expects them. `NULL` leaves out an optional
  one, which takes its default value in GP.

- session:

  A `gp_session`.

## Value

A `pari` object.

## Examples

``` r
if (gp_available()) {
  pari_call("eulerphi", 2^10)
  pari_call("binomial", 50, 25)
  # vecsort([3, 1, 2], , 4): the flag 4 sorts in decreasing order
  pari_call("vecsort", c(3, 1, 2), NULL, 4)
}
#> [3, 2, 1]
```
