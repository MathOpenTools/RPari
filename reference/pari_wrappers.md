# Number theory functions of PARI/GP

Thin wrappers around the PARI/GP functions of the same name without the
`pari_` prefix. Arguments are converted with the same rules as
[`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md):
numbers, `gmp` big integers and rationals, `pari` objects, and character
strings, which are taken as GP code. `NULL` optional arguments are left
out, so GP uses its own defaults.

## Usage

``` r
pari_factor(x, lim = NULL, session = gp_default())

pari_isprime(x, session = gp_default())

pari_ispseudoprime(x, k = NULL, session = gp_default())

pari_issquarefree(x, session = gp_default())

pari_nextprime(x, session = gp_default())

pari_precprime(x, session = gp_default())

pari_prime(n, session = gp_default())

pari_primes(n, session = gp_default())

pari_primepi(x, session = gp_default())

pari_eulerphi(x, session = gp_default())

pari_sigma(x, k = NULL, session = gp_default())

pari_numdiv(x, session = gp_default())

pari_moebius(x, session = gp_default())

pari_omega(x, session = gp_default())

pari_bigomega(x, session = gp_default())

pari_divisors(x, session = gp_default())

pari_core(n, flag = NULL, session = gp_default())

pari_gcd(x, y = NULL, session = gp_default())

pari_lcm(x, y = NULL, session = gp_default())

pari_binomial(n, k = NULL, session = gp_default())

pari_fibonacci(n, session = gp_default())

pari_bernfrac(n, session = gp_default())

pari_polcyclo(n, v = NULL, session = gp_default())
```

## Arguments

- x, y, n, k:

  Arguments of the GP function (see the GP manual).

- lim:

  For `pari_factor()`, the trial division bound.

- session:

  A
  [`gp_session()`](https://mathopentools.github.io/RPari/reference/gp_session.md);
  the default session if missing.

- flag:

  GP `flag` argument.

- v:

  For `pari_polcyclo()`, the variable name (default `"x"`).

## Value

A `pari` object; use
[`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md) to
convert it. The predicates (`pari_isprime()`, `pari_ispseudoprime()`,
`pari_issquarefree()`) return an R logical.

## Details

|  |  |  |
|----|----|----|
| Function | GP | Computes |
| `pari_factor(x, lim)` | `factor` | factorization (primes and exponents) |
| `pari_isprime(x)` | `isprime` | proven primality (logical) |
| `pari_ispseudoprime(x, k)` | `ispseudoprime` | BPSW test (logical) |
| `pari_issquarefree(x)` | `issquarefree` | squarefree test (logical) |
| `pari_nextprime(x)` | `nextprime` | least prime `>= x` |
| `pari_precprime(x)` | `precprime` | greatest prime `<= x` |
| `pari_prime(n)` | `prime` | the `n`-th prime |
| `pari_primes(n)` | `primes` | the first `n` primes |
| `pari_primepi(x)` | `primepi` | number of primes `<= x` |
| `pari_eulerphi(x)` | `eulerphi` | Euler's totient |
| `pari_sigma(x, k)` | `sigma` | sum of the `k`-th powers of the divisors |
| `pari_numdiv(x)` | `numdiv` | number of divisors |
| `pari_moebius(x)` | `moebius` | Möbius function |
| `pari_omega(x)` | `omega` | number of distinct prime factors |
| `pari_bigomega(x)` | `bigomega` | prime factors with multiplicity |
| `pari_divisors(x)` | `divisors` | the divisors, in increasing order |
| `pari_core(n, flag)` | `core` | squarefree part |
| `pari_gcd(x, y)` | `gcd` | greatest common divisor |
| `pari_lcm(x, y)` | `lcm` | least common multiple |
| `pari_binomial(n, k)` | `binomial` | binomial coefficient |
| `pari_fibonacci(n)` | `fibonacci` | Fibonacci number |
| `pari_bernfrac(n)` | `bernfrac` | Bernoulli number, as a fraction |
| `pari_polcyclo(n, v)` | `polcyclo` | `n`-th cyclotomic polynomial |

Any other GP function is available with
[`pari_call()`](https://mathopentools.github.io/RPari/reference/pari_call.md).

## References

The PARI Group (2024). *PARI/GP version 2.17*, Univ. Bordeaux.
<https://pari.math.u-bordeaux.fr/>

## Examples

``` r
if (gp_available()) {
  pari_factor("2^64 + 1") # GP code: exact, beyond doubles
  pari_isprime("2^61 - 1")
  as_r(pari_eulerphi(1000))
  pari_polcyclo(12)
}
#> x^4 - x^2 + 1
```
