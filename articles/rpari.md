# Number theory with rpari

`rpari` runs [PARI/GP](https://pari.math.u-bordeaux.fr/) (The PARI Group
2024) from R, in the manner of the Python package cypari2 (The SageMath
Developers 2024). The chunks below run only when `gp` is installed.

``` r

library(rpari)
gp_version()
#> [1] '2.17.3'
```

## Exact arithmetic

Results stay in `gp` as `pari` objects, so they keep full precision. R
doubles are exact only up to 2^53: give larger numbers as GP code or as
`gmp` big integers.

``` r

f <- pari_factor("2^128 + 1")
f
#> [59649589127497217, 1; 5704689200685129054721, 1]
x <- gp("2^128 + 1")
x %% pari("59649589127497217")
#> 0
```

Written as an R number, `59649589127497217` would be rounded to a double
before reaching `gp`; `rpari` warns when that happens.

[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md)
converts a value to R. Big integers become
[`gmp::bigz`](https://rdrr.io/pkg/gmp/man/biginteger.html) when the
`gmp` package is installed:

``` r

as_r(pari_fibonacci(150))
#> Big Integer ('bigz') :
#> [1] 9969216677189303386214405760200
as_r(pari_bernfrac(12))
#> Big Rational ('bigq') :
#> [1] -691/2730
as_r(pari_divisors(360))
#>  [1]   1   2   3   4   5   6   8   9  10  12  15  18  20  24  30  36  40  45  60
#> [20]  72  90 120 180 360
```

## Calling any GP function

The `pari_*` wrappers cover common number theory functions. Every other
GP function is reached through `P`: `P$name(...)` calls the GP function
`name`, like `pari.name(...)` in cypari2, and `P$` completes the names
in RStudio.
[`pari_help()`](https://mathopentools.github.io/RPari/reference/pari_help.md)
shows gp’s help and
[`pari_functions()`](https://mathopentools.github.io/RPari/reference/pari_functions.md)
lists the functions, by section if you like (see
[`pari_sections()`](https://mathopentools.github.io/RPari/reference/pari_functions.md)):

``` r

P$znprimroot(23)
#> Mod(5, 23)
P$quadclassunit(-47)
#> [5, [5], [Qfb(2, 1, 6)], 1]
pari_help("quadclassunit")
#> quadclassunit(D,{flag=0},{tech=[]}): compute the structure of the class group 
#> and the regulator of the quadratic field of discriminant D. See manual for the 
#> optional technical parameters.
head(pari_functions(section = "elliptic"), 10)
#>  [1] "ell2cover"       "elladd"          "ellak"           "ellan"          
#>  [5] "ellanalyticrank" "ellap"           "ellbil"          "ellbsd"         
#>  [9] "ellcard"         "ellchangecurve"
```

`pari_call("name", ...)` does the same as `P$name(...)` when the name is
in a variable.
[`gp_run()`](https://mathopentools.github.io/RPari/reference/gp_run.md)
defines new GP functions:

``` r

gp_run("rad(n) = factorback(factor(n)[, 1])")
as_r(gp("vector(12, n, rad(n))"))
#>  [1]  1  2  3  2  5  6  7  2  3 10 11  6
```

## An OEIS sequence

The exponents `p` for which `2^p - 1` is prime are the Mersenne
exponents, sequence [A000043](https://oeis.org/A000043) of the OEIS
(OEIS Foundation Inc. 2026). The search runs in `gp`; only the result
comes back to R.

``` r

mersenne <- gp("select(p -> ispseudoprime(2^p - 1), primes(40))")
as_r(mersenne)
#>  [1]   2   3   5   7  13  17  19  31  61  89 107 127
```

The same terms can be checked one by one from R:

``` r

p <- c(2, 3, 5, 7, 11, 13)
vapply(p, function(k) pari_isprime(sprintf("2^%d - 1", k)), logical(1))
#> [1]  TRUE  TRUE  TRUE  TRUE FALSE  TRUE
```

## Sessions and errors

Each call uses the default session unless one is given. A GP error
becomes an R error of class `rpari_error`, and the session goes on:

``` r

s <- gp_session(timeout = 10)
tryCatch(gp("1/0", s), rpari_error = conditionMessage)
#> [1] "PARI/GP error: _/_: impossible inverse in gdiv: 0."
gp("2 + 2", s)
#> 4
gp_stop(s)
```

## References

OEIS Foundation Inc. 2026. *Entry A000043 in the On-Line Encyclopedia of
Integer Sequences: Mersenne Exponents*.
[Https://oeis.org/A000043](https://oeis.org/A000043).

The PARI Group. 2024. *PARI/GP Version `2.17`*. Univ. Bordeaux.
<https://pari.math.u-bordeaux.fr/>.

The SageMath Developers. 2024. *Cypari2: Python Interface to the Number
Theory Library PARI/GP*. <https://github.com/sagemath/cypari2>.
