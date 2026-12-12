# PARI/GP version

PARI/GP version

## Usage

``` r
gp_version(session = gp_default())
```

## Arguments

- session:

  A `gp_session`.

## Value

The version of PARI/GP used by the session, as a
[numeric_version](https://rdrr.io/r/base/numeric_version.html).

## Examples

``` r
if (gp_available()) gp_version()
#> [1] ‘2.17.3’
```
