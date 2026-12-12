# rpari for cypari2 users

``` r

library(rpari)
```

`rpari` follows the model of
[cypari2](https://github.com/sagemath/cypari2), the Python interface to
PARI used by SageMath: results are references to PARI values, arithmetic
happens in PARI, and conversion to the host language is explicit.

| cypari2 (Python)        | rpari (R)                                    |
|-------------------------|----------------------------------------------|
| `pari = cypari2.Pari()` | `s <- gp_session()` (or the default session) |
| `pari("x^2 + 1")`       | `gp("x^2 + 1")`                              |
| `pari(5)`               | `pari(5)`                                    |
| `pari.factor(n)`        | `pari_factor(n)`                             |
| `pari.eulerphi(n)`      | `pari_eulerphi(n)`                           |
| any `pari.fun(...)`     | `pari_call("fun", ...)`                      |
| `Gen`                   | `pari` object                                |
| `x + y`, `x ** 2`       | `x + y`, `x^2`                               |
| `x[0]` (0-based)        | `x[1]` (1-based, as in GP)                   |
| `int(x)`, `x.sage()`    | `as_r(x)`, `as.integer(x)`                   |
| `PariError`             | `rpari_error`                                |
| `pari.allocatemem()`    | `gp_session(parisize = , parisizemax = )`    |

The main difference is underneath. cypari2 links the PARI C library into
Python; `rpari` runs the `gp` program and talks to it through pipes.
That costs about a millisecond per call, but needs no compiler, works
wherever gp is installed, and a crash or runaway computation in PARI
cannot take R down with it. A `libpari` backend, linked like cypari2, is
planned as an option.

``` r

x <- gp("x")
p <- x^4 + 1
p
#> x^4 + 1
pari_call("polisirreducible", p)
#> 1
pari_call("factormod", p, 17)
#> [Mod(1, 17)*x + Mod(2, 17), 1; Mod(1, 17)*x + Mod(8, 17), 1; Mod(1, 17)*x + Mod(9, 17), 1; Mod(1, 17)*x + Mod(15, 17), 1]
```
