# chanwer Agent Guide

This repository is an R package that provides ChanWe visual themes for
`ggplot2`, a native Typst table generator, and Quarto reporting helpers.

Use this file as the fast path when deciding what to call and where to
look.

## Start Here

- Read `README.md` first for the public usage patterns.
- Read `DESCRIPTION` for package metadata and dependencies.
- Read `_pkgdown.yml` for the intended public reference structure.

## Canonical Entry Points

- Use `theme_chanwe()` for `ggplot2` themes.
- Use `chanwe_title()` when a title needs the orange mono-caps eyebrow.
- Use `chanwe_subtitle()` when a subtitle needs a note line or a KPI
  scoreboard (`chanwe_kpi()`); plain subtitles need no helper.
- Use `chanwe_caption()` for the source line, drawn as a mono label (`caption_style = "stamp"` for the 2.x orange stamp).
- Use `scale_color_chanwe_focus()` / `scale_fill_chanwe_focus()` when a
  chart has a series that matters (v2 rule C1: orange focus, slate
  context); `scale_color_chanwe_d()` / `scale_fill_chanwe_d()` only for
  charts with no focus; `_c` variants for continuous gradients.
- Use `geom_chanwe_col()` / `geom_chanwe_bar()` for bars (3px rounded
  ends, pill legend keys); `key_glyph = draw_key_chanwe_pill` elsewhere.
- Use `chanwe_kbl()` for tables in Quarto Typst PDF reports.
- Use `chanwe_load_fonts()` to register the bundled brand fonts (called
  automatically by `theme_chanwe()`); it warns when a file is missing.
- Use `chanwe_reporting_css()` for Quarto HTML report styling.

## Decision Rules

- If the user is styling a `ggplot2` chart, start in `R/ggplot2-theme.R`.
- If the header layout (title/subtitle/KPI/caption grobs) is involved,
  start in `R/ggplot2-elements.R` — the layout maps live in its comments.
- If the user is styling a table, start in `R/kbl-theme.R`.
- If the user needs colors or reporting tokens, start in `R/palette.R`.
- If the user is rendering a Quarto or Typst example, inspect
  `chanwer-showcase-pdf.qmd` (static, chanwe-report-typst) or
  `chanwer-showcase-html.qmd` (static + interactive HTML) and
  `_extensions/chanwe-report/`.

## ggplot2 Notes

- `theme_chanwe()` takes `bg_color` (not `background`): `"paper"`
  (default), `"white"`, `"sunken"`, `"slate"`, `"transparent"`, or any
  hex string. Every named surface is a `brand.yml` token; beige is
  retired and errors.
- Every value comes from `chanwe_tokens` in `R/brand-tokens.R`, generated
  by chanwe-brandbook from `brand/tokens/tokens.json` and synced here
  (`brand:sync`). Never edit that file; change tokens.json in the
  brandbook. In code read colours with `.cw_tk("<name>")` or
  `chanwe_tokens$plot$...`, and build tints with `.cw_mix()` /
  `.cw_alpha()`. `tests/testthat/test-token-drift.R` fails on any hex
  string literal that is not a token.
- The v2 look (brand-v2 Q3): horizontal slate grid only, no axis lines or
  ticks, mono labels and captions at the compact size, pill legend keys,
  rounded bars, tables as panes (tint header, hairline rows, 16px).
  Snapshot tests (vdiffr) live in `tests/testthat/test-snapshots.R`;
  review changes with `testthat::snapshot_review()`.
- Fonts follow the brand guide: Satoshi for text, Schibsted Grotesk for
  titles, JetBrains Mono for eyebrows, labels and metadata; Cormorant
  Garamond only for editorial italics and numerals. Inter is retired. The
  TTF/WOFF2 files live in `inst/fonts` (copied from chanwe-brandbook
  `brand/fonts`); `.chanwe_font_files` in `R/utils.R` lists what
  `chanwe_load_fonts()` registers. No Google Fonts or other font CDN.
- The eyebrow only appears when the title uses
  `chanwe_title(text, eyebrow = ...)`.
- The header separator rule is drawn by the custom subtitle/title grobs;
  control it with `header_line` and `has_subtitle`.
- Labels are encoded with ASCII unit separators (`\x1F`, `\x1E`) and
  decoded by the custom elements — never construct those strings by hand.
- Fonts resolve through `systemfonts`; render with `ragg` devices
  (`dev = "ragg_png"`).

## Typst Table Notes

- `chanwe_kbl()` emits a raw `{=typst}` block via `knitr::asis_output()`.
  It requires the document to be rendered with the `chanwe-report-typst`
  format (the `_t` token dictionary comes from the template).
- `density = "spacious"` for presentation output; `"compact"` for dense
  report output.
- `focus = "<column>"` marks the one column that matters (ink tab, bold on
  white) in `chanwe_kbl()`, `chanwe_gt()` and `chanwe_reactable()`. Use it
  when the title speaks of that column; never more than one. Do not build it
  by hand with `highlight_cols` (a flat tint for a group of columns).
- In a `.chanwe-exhibit` use `style = "exhibit"` and give the Div
  `table="true"`. It only writes the call; chanwe-brand's
  `chanwe-exhibit-table` draws it. Change that look there, never here.
- Cell text is escaped for Typst markup; `col_colors` values are raw
  Typst expressions and are NOT escaped.

## Quarto And Typst Notes

- For Typst/PDF output, prefer PNG-backed plot rendering:
  - `dev: ragg_png`
  - `fig-format: png`
- The main reference examples are `chanwer-showcase-pdf.qmd` (every static
  pattern: ggplot2 + `chanwe_kbl()`) and `chanwer-showcase-html.qmd` (the
  same plus `chanwe_gt()`, `chanwe_highchart()`, `chanwe_reactable()`).
- The Quarto extension lives under `_extensions/chanwe-report/`
  (template, filters, fonts, assets).

## Development Workflow

- Re-document after changing roxygen comments:
  `Rscript -e "devtools::document()"`
- Run tests:
  `Rscript -e "devtools::test()"`
- Full check (must stay at 0 errors / 0 warnings / 0 notes):
  `Rscript -e "devtools::check()"`
- Build + install locally:
  `R CMD build . && R CMD INSTALL chanwer_<version>.tar.gz`

## Documentation Expectations

- Keep README examples canonical and copy-pasteable.
- Keep roxygen examples aligned with the recommended public usage.
  Examples must not print plots (custom fonts are unavailable on check
  devices) — assign them to variables instead.
- If you add a public helper, add it to `_pkgdown.yml`.
- If you change ggplot title behavior, verify both plain R plots and
  Typst/Quarto rendering paths.
- Keep R code strings ASCII-only (use `\uXXXX` escapes); non-ASCII is
  fine in comments.

## Versioning and releases

This package is versioned and released; CHANWE Espacios ships a pinned release in its downloads menu, so unreleased
changes do not reach anyone. Never move, delete or re-upload a published tag or release.

- Versions are `vMAJOR.MINOR.PATCH`, the same as `Version:` in `DESCRIPTION`: PATCH for fixes, MINOR for new
  functions or changed defaults, MAJOR when an exported function or argument is removed or renamed.
- Record every change at the top of `NEWS.md` under `# chanwer (development version)`.
- To release, on an up-to-date `main`: rename that heading to `# chanwer X.Y.Z`, set `Version: X.Y.Z`, merge that,
  then run `scripts/release.sh X.Y.Z`. It tags `vX.Y.Z-r2` and publishes a release on Forgejo (`tea release create`,
  where the desktop app downloads it; needs `tea` logged in and `jq`) and its copy on GitHub, with `chanwer-vX.Y.Z.zip`
  (the package source with `.Rbuildignore` applied; `remotes::install_local()` installs it),
  `chanwer-catalogue-vX.Y.Z.zip` (`scripts/export-catalogue.R`: the manifest and images chanwe-brandbook's
  «Visualizaciones de papel» pulls; a new builder or style needs its entry there), each zip's `.sha256` and the notes.
- Never move or delete a published tag or release; fix forward with a new version.
- Then raise the pin in chanwe-desktop-app `components.lock.json`; the next desktop release carries it.
