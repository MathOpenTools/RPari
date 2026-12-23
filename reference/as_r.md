# Convert a PARI object to R

|  |  |
|----|----|
| PARI | R |
| `t_INT` | integer; double up to 2^53; else [gmp::bigz](https://rdrr.io/pkg/gmp/man/biginteger.html) or character |
| `t_FRAC` | [gmp::bigq](https://rdrr.io/pkg/gmp/man/bigrational.html) (character without gmp) |
| `t_REAL` | double |
| `t_COMPLEX` | complex |
| `t_VEC`, `t_COL` | vector if all numbers of one type, else list |
| `t_MAT` | matrix (a list matrix when the entries are not numbers) |
| `t_STR` | character |
| other types (polynomials, `Mod`, series…) | character, as gp prints them |

## Usage

``` r
as_r(x, ...)

# S3 method for class 'pari'
as_r(x, bigint = getOption("rpari.bigint", "auto"), ...)
```

## Arguments

- x:

  A `pari` object.

- ...:

  Unused.

- bigint:

  How to return integers: `"auto"` (as above), `"bigz"` (always
  [gmp::bigz](https://rdrr.io/pkg/gmp/man/biginteger.html)), `"double"`
  or `"character"`.

## Value

An R value.

## Details

Integers among fractions count as fractions, in a
[gmp::bigq](https://rdrr.io/pkg/gmp/man/bigrational.html) vector. A
number too large for a double becomes `Inf` or `-Inf`, with a warning.

## Examples

``` r
if (gp_available()) {
  as_r(gp("[1, 2/3, 2^100, 1.5 + I]"))
  as_r(gp("[1, 2; 3, 4]"))
}
#>      [,1] [,2]
#> [1,]    1    2
#> [2,]    3    4
```
