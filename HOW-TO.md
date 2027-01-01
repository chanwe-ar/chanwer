# How to

## Install

```r
pak::pak("chanwe-ar/chanwer")
```

For development, from the checkout: `devtools::install(".")`.

## Mark the column that matters in a table

`chanwe_kbl(df, focus = "Actual")`; the same argument in `chanwe_gt()` and `chanwe_reactable()`. Inside a report's
exhibit add `style = "exhibit"`. Details: `docs/en/guide.md`, «A table».

## Check

`Rscript -e "devtools::check()"`: it must stay at 0 errors, 0 warnings and 0 notes. Each pull request runs the same
check (`.forgejo/workflows/gate.yml`).

## Change something

Branch from `origin/dev`, record the change at the top of `NEWS.md` under `# chanwer (development version)`, open the
pull request into `dev` with `tea pr create --repo chanwe-ar/chanwer --base dev --head <branch>`.

## Release

Rename the `NEWS.md` heading to `# chanwer X.Y.Z`, set `Version: X.Y.Z` in `DESCRIPTION`, merge into `dev` and ship
`dev` into `main`; then, on an up-to-date `main`, `scripts/release.sh X.Y.Z` (Forgejo first, then the GitHub copy).
Raise the pin in chanwe-desktop-app's `components.lock.json` afterwards. Details: `AGENTS.md`, «Versioning and
releases».
