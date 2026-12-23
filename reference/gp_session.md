# Start a gp session

Starts the PARI/GP calculator `gp` as a background process that stays
open, so that values computed in one call are still there in the next.
Most users never call this: the first call to
[`gp()`](https://mathopentools.github.io/RPari/reference/gp.md) or any
`pari_*` function starts a default session (see
[`gp_default()`](https://mathopentools.github.io/RPari/reference/gp_default.md)).

## Usage

``` r
gp_session(
  parisize = 8e+06,
  parisizemax = 1e+09,
  timeout = 60,
  path = gp_path()
)
```

## Arguments

- parisize:

  Initial size of the PARI stack, in bytes.

- parisizemax:

  Size the stack may grow to, in bytes.

- timeout:

  Seconds to wait for each command; a longer computation is interrupted
  and raises an error of class `rpari_timeout`. The session stays
  usable, except where the interrupt ends `gp` (Windows sends
  CTRL+BREAK): then it stops, and
  [`gp_default()`](https://mathopentools.github.io/RPari/reference/gp_default.md)
  starts a new one.

- path:

  Path to the `gp` program.

## Value

A `gp_session` object.

## See also

[`gp_stop()`](https://mathopentools.github.io/RPari/reference/gp_stop.md),
[`gp_default()`](https://mathopentools.github.io/RPari/reference/gp_default.md)

## Examples

``` r
if (gp_available()) {
  s <- gp_session()
  gp("2^64 + 1", session = s)
  gp_stop(s)
}
```
