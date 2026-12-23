# Converting between PARI and R

``` r

library(rpari)
```

Values cross between R and gp in two directions:
[`pari()`](https://mathopentools.github.io/RPari/reference/pari.md) (and
every function that takes arguments) writes R values as GP code, and
[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md)
reads a PARI value back into R. Values stay in gp in between, so a long
computation never loses precision on the way.

## From R to PARI

| R | GP |
|----|----|
| integer, logical | integer (`TRUE` is `1`) |
| double, whole and below 2^53 | integer |
| double, otherwise | real (a warning if it is whole: see below) |
| complex | `a + b*I` |
| [`gmp::bigz`](https://rdrr.io/pkg/gmp/man/biginteger.html), [`gmp::bigq`](https://rdrr.io/pkg/gmp/man/bigrational.html) | integer, fraction |
| vector of length \> 1 | row vector `[...]` |
| matrix | matrix `[a, b; c, d]` |
| list | vector of the converted elements |
| character | **GP code**, not a string |
| `pari` object | the object itself |

``` r

pari(c(1, 2, 3))
#> [1, 2, 3]
pari(matrix(1:4, 2, byrow = TRUE))
#> [1, 2; 3, 4]
pari(list(1L, "x^2", 2 + 3i))
#> [1, x^2, 2 + 3*I]
pari("Mod(3, 7)^100")
#> Mod(4, 7)
```

Text is taken as GP code because that is how most values are written in
GP: polynomials, [`Mod()`](https://rdrr.io/r/base/complex.html),
`quadgen()`, `x + O(x^10)`. For a GP string, use
[`gp_string()`](https://mathopentools.github.io/RPari/reference/gp_string.md):

``` r

pari(gp_string("hello"))
#> hello
```

### Big integers

An R double holds whole numbers exactly only up to 2^53. Beyond that,
the number you typed is not the number R stores, so `rpari` sends it as
a real and warns. Give big integers as GP code or as
[`gmp::bigz`](https://rdrr.io/pkg/gmp/man/biginteger.html):

``` r

pari("2^64 + 1")
#> 18446744073709551617
pari(gmp::as.bigz("18446744073709551617"))
#> 18446744073709551617
```

## From PARI to R

| PARI type | R |
|----|----|
| `t_INT` | integer; double up to 2^53; [`gmp::bigz`](https://rdrr.io/pkg/gmp/man/biginteger.html) beyond |
| `t_FRAC` | [`gmp::bigq`](https://rdrr.io/pkg/gmp/man/bigrational.html) |
| `t_REAL` | double |
| `t_COMPLEX` | complex |
| `t_VEC`, `t_COL` | vector when all entries are numbers of one type (with fractions, integers become fractions too), else a list |
| `t_MAT` | matrix |
| `t_STR` | character |
| anything else (`t_POL`, `t_INTMOD`, `t_SER`…) | character, as gp prints it |

``` r

as_r(gp("[1, 2, 3]"))
#> [1] 1 2 3
as_r(gp("2^100"))
#> Big Integer ('bigz') :
#> [1] 1267650600228229401496703205376
as_r(gp("-691/2730"))
#> Big Rational ('bigq') :
#> [1] -691/2730
as_r(gp("[1, 2; 3, 4]"))
#>      [,1] [,2]
#> [1,]    1    2
#> [2,]    3    4
as_r(gp("[1, \"a\", x^2]"))
#> [[1]]
#> [1] 1
#> 
#> [[2]]
#> [1] "a"
#> 
#> [[3]]
#> [1] "x^2"
```

The `bigint` argument (or the option `rpari.bigint`) fixes how integers
come back, which is handy when a column must have one type:

``` r

x <- gp("[1, 2^70]")
as_r(x, bigint = "bigz")
#> Big Integer ('bigz') object of length 2:
#> [1] 1                      1180591620717411303424
as_r(x, bigint = "character")
#> [1] "1"                      "1180591620717411303424"
as_r(x, bigint = "double")
#> [1] 1.000000e+00 1.180592e+21
```

Without the `gmp` package, big integers and fractions come back as
character strings.

A double holds numbers up to about 1.8e308. A larger one becomes `Inf`
or `-Inf`, with a warning;
[`as.character()`](https://rdrr.io/r/base/character.html) keeps its
digits.

## Base R generics

[`as.integer()`](https://rdrr.io/r/base/integer.html),
[`as.numeric()`](https://rdrr.io/r/base/numeric.html),
[`as.logical()`](https://rdrr.io/r/base/logical.html),
[`as.complex()`](https://rdrr.io/r/base/complex.html),
[`as.character()`](https://rdrr.io/r/base/character.html),
[`as.vector()`](https://rdrr.io/r/base/vector.html),
[`as.list()`](https://rdrr.io/r/base/list.html) and
[`as.matrix()`](https://rdrr.io/r/base/matrix.html) work on `pari`
objects:

``` r

v <- pari_divisors(28)
as.numeric(v)
#> [1]  1  2  4  7 14 28
sum(as.numeric(v)) == 2 * 28
#> [1] TRUE
```
