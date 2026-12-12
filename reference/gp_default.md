# The default gp session

Returns the session used when no `session` argument is given, starting
it (or restarting it, if it has stopped) when needed.

## Usage

``` r
gp_default()
```

## Value

A `gp_session` object.

## Examples

``` r
if (gp_available()) gp_default()
#> <gp_session> /usr/bin/gp (running)
```
