# Contributing to rpari

Thank you for helping. Bug reports, ideas and pull requests are welcome
on [GitHub](https://github.com/MathOpenTools/RPari).

## Reporting a bug or asking for a feature

Open an
[issue](https://github.com/MathOpenTools/RPari/issues/new/choose) with a
small example that shows the problem, what you expected and what
happened, and your operating system and R version
([`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html)). Security
problems are not reported in issues: see
[SECURITY.md](https://mathopentools.github.io/RPari/SECURITY.md).

## Changing the code

1.  Fork the repository and create a branch from `main`.
2.  Install [PARI/GP](https://pari.math.u-bordeaux.fr/) (the `gp`
    program, from your system’s package manager) and the development
    dependencies: `Rscript -e 'devtools::install_dev_deps()'`.
3.  Make the change, with tests for it.
4.  Run `make check` (formatting, lint and tests); it must pass.
5.  Add a line to `NEWS.md` under the development version.
6.  Open a pull request that says what changes and why.

Commit messages follow [Conventional
Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`,
`docs:`…), in English.

## Code of conduct

Everyone taking part is expected to follow the [code of
conduct](https://github.com/MathOpenTools/.github/blob/main/CODE_OF_CONDUCT.md).
