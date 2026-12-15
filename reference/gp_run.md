# Run GP code

Runs one or more GP statements, for example a function definition, and
returns what they print. Use
[`gp()`](https://mathopentools.github.io/RPari/reference/gp.md) to
evaluate an expression and keep its value.

## Usage

``` r
gp_run(code, session = gp_default())
```

## Arguments

- code:

  GP code. Several lines are sent as they are, so statements that span
  lines must be inside braces, as in a GP script.

- session:

  A `gp_session`.

## Value

The lines printed by gp, invisibly.

## Examples

``` r
if (gp_available()) {
  gp_run("f(n) = n^2 + n + 41")
  gp("vector(5, n, f(n))")
}
#> [43, 47, 53, 61, 71]
```
