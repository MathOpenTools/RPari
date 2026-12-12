# Stop a gp session

Ends the `gp` process. PARI objects that belong to the session can no
longer be used.

## Usage

``` r
gp_stop(session = .rpari$default)
```

## Arguments

- session:

  A `gp_session`; the default session if missing.

## Value

`NULL`, invisibly.

## Examples

``` r
if (gp_available()) {
  s <- gp_session()
  gp_stop(s)
}
```
