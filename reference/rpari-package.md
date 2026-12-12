# rpari: an interface to PARI/GP for number theory

`rpari` drives a `gp` process (PARI/GP \>= 2.15) from R. Objects stay in
`gp` as `pari` references, like the `Gen` objects of the Python package
cypari2, and are converted to R with
[`as_r()`](https://oeistools.github.io/RPari/reference/as_r.md) only
when asked.

## Details

Start with [`gp()`](https://oeistools.github.io/RPari/reference/gp.md),
[`pari()`](https://oeistools.github.io/RPari/reference/pari.md) and
[`pari_call()`](https://oeistools.github.io/RPari/reference/pari_call.md),
or the [number theory
wrappers](https://oeistools.github.io/RPari/reference/pari_wrappers.md).
A default session starts on first use
([`gp_default()`](https://oeistools.github.io/RPari/reference/gp_default.md));
[`gp_session()`](https://oeistools.github.io/RPari/reference/gp_session.md)
starts independent ones.

Options: `rpari.gp` (path to `gp`), `rpari.bigint` (default `bigint`
rule of
[`as_r()`](https://oeistools.github.io/RPari/reference/as_r.md)).

## See also

Useful links:

- <https://oeistools.github.io/RPari/>

- <https://github.com/oeistools/RPari>

- Report bugs at <https://github.com/oeistools/RPari/issues>

## Author

**Maintainer**: Enrique Pérez Herrero <energycode.org@gmail.com>

Authors:

- Enrique Pérez Herrero <energycode.org@gmail.com>
