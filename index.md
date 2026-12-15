# rpari

[![R-CMD-check](https://github.com/MathOpenTools/RPari/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/MathOpenTools/RPari/actions/workflows/R-CMD-check.yaml)
[![lint](https://github.com/MathOpenTools/RPari/actions/workflows/lint.yaml/badge.svg)](https://github.com/MathOpenTools/RPari/actions/workflows/lint.yaml)
[![R](https://img.shields.io/badge/R-%3E%3D%204.1.0-blue)](https://cran.r-project.org/)
[![License: GPL
v2+](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](https://github.com/MathOpenTools/RPari/blob/main/LICENSE)

**rpari** brings [PARI/GP](https://pari.math.u-bordeaux.fr/), the
computer algebra system for number theory, to R. Factor 100-digit
integers, prove primality, work with polynomials, `Mod` values, number
fields, elliptic curves and modular forms, and get the results back as R
integers, `gmp` big numbers, vectors and matrices.

It follows the design of [cypari2](https://github.com/sagemath/cypari2),
the PARI interface of SageMath: results are **references to PARI
values**, arithmetic on them happens in PARI, and nothing is converted
(or rounded) until you ask.

Documentation: **<https://mathopentools.github.io/RPari/>**

## Why rpari

- **The whole of GP from R.** All of the ~1,200 GP functions are one
  `P$` away, and the common number theory ones have `pari_*` wrappers.
- **Exact by default.** Integers of any size, fractions, polynomials and
  algebraic numbers stay in gp;
  [`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md)
  returns [`gmp::bigz`](https://rdrr.io/pkg/gmp/man/biginteger.html) and
  [`gmp::bigq`](https://rdrr.io/pkg/gmp/man/bigrational.html) when R’s
  doubles would lose digits.
- **Safe.** gp runs as a separate process: a GP error is an R condition,
  a runaway computation is interrupted by a timeout, and nothing PARI
  does can crash R.
- **Nothing to compile.** It needs only the `gp` program, from your
  system’s package manager.

## Installation

Install PARI/GP 2.15 or later:

| System | Command |
|----|----|
| Debian, Ubuntu | `sudo apt install pari-gp` |
| Fedora | `sudo dnf install pari-gp` |
| macOS | `brew install pari` |
| Windows | installer from the [PARI/GP download page](https://pari.math.u-bordeaux.fr/download.html) |

Then install rpari from GitHub:

``` r

# install.packages("pak")
pak::pak("MathOpenTools/RPari")
```

If `gp` is not on the `PATH`, set `options(rpari.gp = "/path/to/gp")` or
the environment variable `RPARI_GP`. Check with
[`gp_available()`](https://mathopentools.github.io/RPari/reference/gp_available.md)
and
[`gp_version()`](https://mathopentools.github.io/RPari/reference/gp_version.md).

## A tour

``` r

library(rpari)
```

### Number theory

``` r

pari_factor("2^128 + 1")      # GP code: exact beyond R's doubles
#> [59649589127497217, 1; 5704689200685129054721, 1]
pari_isprime("2^127 - 1")     # proven, not probable
#> [1] TRUE
pari_eulerphi(1000)
#> 400
pari_divisors(360)
#> [1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20, 24, 30, 36, 40, 45, 60, 72, 90, 120, 180, 360]
pari_polcyclo(30)
#> x^8 + x^7 - x^5 - x^4 - x^3 + x + 1
```

### Any GP function

`P$name(...)` calls any GP function, like `pari.name(...)` in cypari2;
`P$` completes the names in RStudio, and
[`pari_help()`](https://mathopentools.github.io/RPari/reference/pari_help.md)
explains them:

``` r

P$znprimroot(1000003)               # a primitive root
#> Mod(2, 1000003)
P$quadclassunit(-1000003)           # class group of Q(sqrt(-1000003))
#> [105, [105], [Qfb(71, 23, 3523)], 1]
E <- P$ellinit(c(0, 0, 1, -1, 0))   # the elliptic curve 37a
P$ellanalyticrank(E)                # its rank and L'(E, 1)
#> [1, 0.30599977383405230182048368332167647445]
pari_help("ellanalyticrank")
#> ellanalyticrank(E,{eps}): returns the order of vanishing at s=1 of the 
#> L-function of the elliptic curve E and the value of the first nonzero 
#> derivative. To determine this order, it is assumed that any value less than eps 
#> is zero. If no value of eps is given, 2^(-bitprecision/2) is used.
length(pari_functions())
#> [1] 1165
```

### PARI objects

[`gp()`](https://mathopentools.github.io/RPari/reference/gp.md)
evaluates GP code and keeps the result in gp. Arithmetic, comparisons,
math functions and indexing work on it directly:

``` r

x <- gp("2^200 + 1")
x %% 1009
#> 663
x > pari("10^60")
#> [1] TRUE
p <- gp("x^6 - 1")
pari_call("factor", p)
#> [x - 1, 1; x + 1, 1; x^2 - x + 1, 1; x^2 + x + 1, 1]
v <- gp("primes(10)")
v[10]
#> 29
```

### Back to R

[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md)
picks the closest R type:

``` r

as_r(gp("fibonacci(120)"))     # gmp::bigz
#> Big Integer ('bigz') :
#> [1] 5358359254990966640871840
as_r(gp("bernfrac(20)"))       # gmp::bigq
#> Big Rational ('bigq') :
#> [1] -174611/330
as_r(gp("[1, 2; 3, 4]"))       # matrix
#>      [,1] [,2]
#> [1,]    1    2
#> [2,]    3    4
as_r(gp("vector(8, n, moebius(n))"))
#> [1]  1 -1 -1  0 -1  1 -1  0
```

### Your own GP functions

``` r

gp_run("rad(n) = factorback(factor(n)[, 1])")
as_r(gp("vector(15, n, rad(n))"))
#>  [1]  1  2  3  2  5  6  7  2  3 10 11  6 13 14 15
```

### Errors and timeouts

``` r

tryCatch(gp("1/0"), rpari_error = conditionMessage)
#> [1] "PARI/GP error: _/_: impossible inverse in gdiv: 0."
s <- gp_session(timeout = 1)
tryCatch(gp_run("while(1, )", s), error = conditionMessage)
#> [1] "PARI/GP: no answer after 1 s; the command was interrupted"
gp("6 * 7", s)                # the session is still alive
#> 42
gp_stop(s)
```

## Documentation

- [Getting
  started](https://mathopentools.github.io/RPari/articles/rpari.html)
- [Converting between PARI and
  R](https://mathopentools.github.io/RPari/articles/conversion.html)
- [Sessions, errors and
  performance](https://mathopentools.github.io/RPari/articles/sessions.html)
- [rpari for cypari2
  users](https://mathopentools.github.io/RPari/articles/cypari2.html)
- [Function reference](https://mathopentools.github.io/RPari/reference/)

## How it works

rpari starts `gp` with [processx](https://processx.r-lib.org/) and keeps
it running. Each result is stored in a gp variable and wrapped in an R
`pari` object; when R’s garbage collector drops the object, the variable
is freed. Values come back to R as one line of JSON written by a small
GP script (`inst/gp/rpari.gp`).

Computations run at the full speed of PARI’s C library; each call adds a
round trip of under a millisecond, so one call that builds a vector in
gp beats a thousand small ones. A backend that links `libpari` directly,
like cypari2, is planned as an option.

## Related projects

- [cypari2](https://github.com/sagemath/cypari2) and
  [SageMath](https://www.sagemath.org/): PARI from Python.
- [gmp](https://cran.r-project.org/package=gmp): big integers and
  rationals in R, used by rpari for conversion.
- [oeis.tools](https://github.com/MathOpenTools/oeis-tools-R): the
  On-Line Encyclopedia of Integer Sequences from R.

## Citation

``` r

citation("rpari")
```

PARI/GP itself should be cited as: The PARI Group, *PARI/GP version
2.17*, Univ. Bordeaux, <https://pari.math.u-bordeaux.fr/>.

## Contributing

Bug reports, ideas and pull requests are welcome: see
[CONTRIBUTING.md](https://mathopentools.github.io/RPari/CONTRIBUTING.md).
Security problems are reported privately, as
[SECURITY.md](https://mathopentools.github.io/RPari/SECURITY.md)
explains.

## License

GPL (\>= 2), the license of PARI/GP and cypari2. See
[LICENSE](https://mathopentools.github.io/RPari/LICENSE).
