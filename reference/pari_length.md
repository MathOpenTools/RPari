# Number of components of a PARI object

GP's `#x`: the length of a vector or string, the number of columns of a
matrix.

## Usage

``` r
pari_length(x)
```

## Arguments

- x:

  A `pari` object.

## Value

An integer.

## Examples

``` r
if (gp_available()) pari_length(gp("primes(10)"))
#> [1] 10
```
