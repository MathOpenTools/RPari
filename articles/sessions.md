# Sessions, errors and performance

``` r

library(rpari)
```

## The default session

The first call that needs gp starts a session and keeps it for the rest
of the R session;
[`gp_default()`](https://mathopentools.github.io/RPari/reference/gp_default.md)
returns it and
[`gp_stop()`](https://mathopentools.github.io/RPari/reference/gp_stop.md)
ends it (the next call starts a new one).

``` r

gp_default()
#> <gp_session> /usr/bin/gp (running)
```

## Independent sessions

[`gp_session()`](https://mathopentools.github.io/RPari/reference/gp_session.md)
starts another gp process with its own variables, stack size and
timeout. Pass it as `session` to any function:

``` r

s <- gp_session(parisize = 64e6, timeout = 5)
gp_run("N = 10^20 + 39", s)
pari_isprime("N", session = s)
#> [1] TRUE
```

Objects belong to their session: combining objects of two sessions is an
error, and so is using an object after its session stopped.

## Errors

A GP error becomes an R error of class `rpari_error`. Its message is the
last line gp printed, and the whole output is in `gp_output`. The
session keeps running:

``` r

err <- tryCatch(gp("1/0", s), rpari_error = identity)
conditionMessage(err)
#> [1] "PARI/GP error: _/_: impossible inverse in gdiv: 0."
gp("1 + 1", s)
#> 2
```

The other two classes tell when the problem is not in the computation:

| Class | Raised when |
|----|----|
| `rpari_error` | GP reports an error |
| `rpari_timeout` | the command runs past the `timeout`, which is in the field `timeout` |
| `rpari_session_error` | the session has stopped, or `gp` ends |

All of them are ordinary R errors, so `error =` catches them too. A
timeout that also ends `gp` has the last two classes.

## Timeouts

A command that runs longer than the session’s `timeout` (60 seconds by
default) is interrupted with `SIGINT`, the same as pressing Ctrl-C in
gp. The session survives and keeps its variables:

``` r

s2 <- gp_session(timeout = 1)
tryCatch(gp_run("while(1, )", s2), rpari_timeout = conditionMessage)
#> [1] "PARI/GP: no answer after 1 s; the command was interrupted"
gp("2 + 2", s2)
#> 4
gp_stop(s2)
```

## Memory

Each `pari` object is a gp variable. When R’s garbage collector drops an
object, its variable is set to `0` at the next call, so the memory goes
back to gp. Large intermediate results that are only needed in gp are
best kept in gp variables with
[`gp_run()`](https://mathopentools.github.io/RPari/reference/gp_run.md).

`parisize` is gp’s initial stack; gp doubles it as needed up to
`parisizemax` (1 GB by default).

## Performance

`rpari` talks to gp through pipes. The computation itself runs at the
full speed of PARI’s C library; each call adds a round trip of about a
millisecond:

``` r

system.time(for (i in 1:200) gp("1 + 1", s))[["elapsed"]] / 200
#> [1] 0.000345
system.time(gp("factor(2^256 + 1)", s))
#>    user  system elapsed 
#>   0.001   0.000   0.681
```

So prefer one call that does a lot over many small ones: build vectors
with GP’s [`vector()`](https://rdrr.io/r/base/vector.html), `select()`
and [`apply()`](https://rdrr.io/r/base/apply.html) and convert once.

``` r

# 1 call instead of 1000
squarefree <- gp("select(issquarefree, [1..1000])", s)
length(as_r(squarefree))
#> [1] 608
gp_stop(s)
```

## Parallel computing

Each R process has its own default session, so the functions of the
`parallel` package work without any preparation:

``` r

unlist(parallel::mclapply(
  1:4, function(k) as_r(gp(sprintf("bigomega(2^%d - 1)", 60 + k))),
  mc.cores = 2
))
#> [1] 1 3 7 7
```

`mclapply()` does not run in parallel on Windows; use `makeCluster()`
and `parLapply()` there.

- **Objects do not travel.** A `pari` object belongs to the session of
  its process: in another one, it raises an `rpari_session_error`. Send
  GP code or R values, and return the result of
  [`as_r()`](https://mathopentools.github.io/RPari/reference/as_r.md) or
  [`as.character()`](https://rdrr.io/r/base/character.html).
- **Random numbers repeat.** Every session starts with the same seed, so
  `random()` gives the same numbers in all the processes. Give each one
  its own with `gp_run(sprintf("setrand(%d)", k))`.
- **Each session costs time to start**, so parallel computing is worth
  it only for long tasks. Many short calls are faster in one call, as
  above.
