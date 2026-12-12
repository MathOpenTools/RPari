## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

## System requirements

The package runs the `gp` program of PARI/GP (>= 2.15), declared in
`SystemRequirements`. Examples, tests and the vignette run only when `gp`
is found (`gp_available()`), so the checks pass on machines without it.

## Test environments

* Local: Ubuntu, R 4.6, PARI/GP 2.17.3.
* GitHub Actions: ubuntu-latest and macos-latest (R release).
