# Every GP function, by name

`P` gives access to every GP function as an R function: `P$factor(x)` is
`pari_call("factor", x)`, and so on for the whole GP library, like
`pari.factor(x)` in the Python package cypari2. Arguments follow the
rules of
[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md); the
result is a `pari` object. Pass `session = ` to use a session other than
the default one.

## Usage

``` r
P
```

## Format

An object of class `pari_namespace`.

## Details

In RStudio and other editors, typing `P$` completes the names of the GP
functions.
[`pari_functions()`](https://mathopentools.github.io/RPari/reference/pari_functions.md)
lists them and
[`pari_help()`](https://mathopentools.github.io/RPari/reference/pari_help.md)
shows the help of one.

## See also

[`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md),
[`pari_functions()`](https://mathopentools.github.io/RPari/reference/pari_functions.md),
[`pari_help()`](https://mathopentools.github.io/RPari/reference/pari_help.md)

## Examples

``` r
if (gp_available()) {
  P$factor("2^64 + 1")
  P$znprimroot(23)
  E <- P$ellinit(c(0, 0, 1, -1, 0))
  P$ellanalyticrank(E)
  f <- P$eulerphi
  f(1000)
}
#> 400
```
