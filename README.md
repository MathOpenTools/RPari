# rpari

[![R-CMD-check](https://github.com/oeistools/RPari/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/oeistools/RPari/actions/workflows/R-CMD-check.yaml)
[![R](https://img.shields.io/badge/R-%3E%3D%204.1.0-blue)](https://cran.r-project.org/)
[![License: GPL v2+](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](https://github.com/oeistools/RPari/blob/main/LICENSE)

R interface to [PARI/GP](https://pari.math.u-bordeaux.fr/), the computer
algebra system for number theory. `rpari` keeps a `gp` process running and
holds its results as `pari` objects, like the `Gen` objects of the Python
package [cypari2](https://github.com/sagemath/cypari2): values stay exact in
`gp` and are converted to R only when you ask, with big integers and
rationals as [gmp](https://cran.r-project.org/package=gmp) `bigz` and `bigq`.

## Installation

`rpari` needs PARI/GP 2.15 or later:

```sh
sudo apt install pari-gp     # Debian, Ubuntu
brew install pari            # macOS
```

On Windows, install PARI/GP from its
[download page](https://pari.math.u-bordeaux.fr/download.html) and point
`rpari` to `gp.exe` with `options(rpari.gp = "C:/.../gp.exe")`.

Then install the development version of `rpari` from GitHub:

```r
# install.packages("pak")
pak::pak("oeistools/RPari")
```

## Usage

```r
library(rpari)

pari_factor("2^64 + 1")          # GP code is exact beyond doubles
#> [274177, 1; 67280421310721, 1]

pari_isprime("2^61 - 1")
#> [1] TRUE

x <- gp("fibonacci(100)")
as_r(x)                          # a gmp::bigz
#> Big Integer ('bigz') :
#> [1] 354224848179261915075

a <- pari(10)
a / 4                            # arithmetic happens in gp
#> 5/2

pari_call("polcyclo", 12)        # any GP function by name
#> x^4 - x^2 + 1

gp_run("f(n) = n^2 + n + 41")    # define GP functions
as_r(gp("vector(5, n, f(n))"))
#> [1] 43 47 53 61 71
```

Each call starts the default session if needed; `gp_session()` starts
independent ones, with their own stack size and timeout. GP errors raise
an `rpari_error` condition and the session goes on.

## How it works

`rpari` talks to `gp` through pipes ([processx](https://processx.r-lib.org/)).
Computations run at PARI's full speed; each call adds the cost of sending
text and reading the answer, about a millisecond. A direct link to
`libpari`, as in cypari2, is planned as an optional backend.

## License

GPL (>= 2), the license of PARI/GP and cypari2: see `LICENSE`.
