# Help on a GP function

gp's short help ([`?name`](https://rdrr.io/r/base/name.html)) for a
function or a member function.

## Usage

``` r
pari_help(fun, session = gp_default())
```

## Arguments

- fun:

  The name of a GP function, such as `"factor"`.

- session:

  A
  [`gp_session()`](https://mathopentools.github.io/RPari/reference/gp_session.md).

## Value

The help text, as an object that prints as text.

## Examples

``` r
if (gp_available()) pari_help("eulerphi")
#> eulerphi(x): Euler's totient function of x.
```
