# List the GP functions

`pari_sections()` lists the sections of gp's help (`?`), whose numbers
change between PARI versions; `pari_functions()` lists the functions of
the gp library, all of them or those of some sections.

## Usage

``` r
pari_functions(section = NULL)

pari_sections()
```

## Arguments

- section:

  `NULL` for every function, or section numbers or titles from
  `pari_sections()`. Titles match without regard to case, so
  `"elliptic"` selects the elliptic curve functions.

## Value

`pari_functions()`: a sorted character vector. `pari_sections()`: a data
frame with the `number` and `title` of each section that lists
functions.

## Examples

``` r
if (gp_available()) {
  pari_sections()
  length(pari_functions())
  head(pari_functions(section = "elliptic"))
}
#> [1] "RETURN"    "ell2cover" "ellL1"     "elladd"    "ellak"     "ellan"    
```
