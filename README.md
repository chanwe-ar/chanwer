# chanwer

`chanwer` provides ChanWe brand themes for ggplot2 charts, native Typst
tables, and Quarto reporting workflows.

The package is built around a small set of entry points. If you know
which output you are producing, you should be able to choose the right
helper quickly.

## Installation

```r
# install.packages("pak")
pak::pak("chanwe-ar/chanwer")
```

For local development:

```r
devtools::install(".")
```

## What is included

- **Chart builders**: one call for each form of the Chanwe chart catalogue,
  with the orange focus, slate context, quiet mono labels and values already
  placed: `chanwe_bars()` (labelled, ranking, lollipop), `chanwe_lines()`
  (direct, spaghetti), `chanwe_area()`, `chanwe_heatmap()`,
  `chanwe_density()`, `chanwe_dots()`, `chanwe_dumbbell()`, `chanwe_slope()`,
  `chanwe_scatter()`, `chanwe_waterfall()`, `chanwe_stack()`,
  `chanwe_histogram()`, `chanwe_spread()`, `chanwe_bump()`,
  `chanwe_multiples()`, `chanwe_bullet()`, `chanwe_whole()`,
  `chanwe_forecast()`, `chanwe_level_change()` and `chanwe_timeseries()`. Each
  returns a ggplot, so `labs()` and `theme()` still apply.
  `chanwer-catalogue.qmd` shows every one.
- **Series over time on a period axis** (3.6.0): `chanwe_timeseries()` draws
  dated series on a day, month, quarter, half-year or year axis, with lines,
  bars and areas together, a second axis aligned on zero, stacked bars, a
  dotted forecast companion, events (`annotate_chanwe_event()`), reference
  levels (`annotate_chanwe_hline()`) and series breaks
  (`annotate_chanwe_break()`). The axis pieces stand alone:
  `scale_x_chanwe_period()`, `breaks_chanwe_period()`,
  `label_chanwe_period()` (`jun-25`, `T2-25`, `S1-25`, `2025`) and
  `chanwe_period_date()` (`"2026-S2"` → its first day). Radar Macro's R client
  draws its report figures with it (`radar::report_figure()`).
- **Numbers as the web kit prints them**: `chanwe_format_number()` and
  `label_chanwe_number()` write `Intl.NumberFormat("es-AR")`'s output
  exactly (`1.234,5`, `33,4 %`, up to two decimals, half away from zero).
- **Exports with the fonts inside**: `chanwe_save()` writes SVG with the brand
  fonts embedded, and PDF through Typst (`typst` or `quarto typst`) with the
  text as text and every brand font embedded.
- **Images for social media, screens and print** (development version):
  `chanwe_social_plot()` and `chanwe_social_table()` draw a finished image in
  the Chanwe frame (orange tab, header that states the finding, chart or table,
  a footer with the source after an orange «FUENTE» pill) for Instagram
  (`portrait` 1080 × 1350, `story`, `square`), a screen (`desktop`, 16:9) or an
  A4 page (`print`, `print_landscape`, vector PDF). See
  [Social and print templates](#social-and-print-templates).
- **Interactive builders**: the same charts on highcharter, for HTML: `chanwe_hc_bars()`, `chanwe_hc_lines()`,
  `chanwe_hc_area()`, `chanwe_hc_scatter()`, `chanwe_hc_heatmap()` and `chanwe_hc_stack()`. Header arguments
  (`title`, `subtitle`, `eyebrow`, `caption`) go straight in. Docs: `docs/es/guide.md`, `docs/en/guide.md`.
- `chanwe_palette()` — exact named color tokens and grouped palettes
  (core brand, `p13`/`p14`/`p15` ramps, `mb` main-brand scale, semantic,
  and the editorial 8-color chart palette).
- `theme_chanwe()` — the CHANWE v2 ggplot2 theme (horizontal slate grid,
  no axis lines, mono labels at the compact size, pill legend keys) with
  custom title, subtitle, KPI-scoreboard, and caption elements.
- `scale_color_chanwe_focus()` / `scale_fill_chanwe_focus()` and
  `chanwe_focus_colors()` — the v2 colour rule: the focus series in
  orange, every other series on the slate ramp.
- `geom_chanwe_col()` / `geom_chanwe_bar()` — bars with 3px rounded ends;
  `draw_key_chanwe_pill()` — the pill legend key.
- `chanwe_title()`, `chanwe_subtitle()`, `chanwe_kpi()`,
  `chanwe_caption()` — label helpers for the full header treatment.
- `scale_color_chanwe_d()` / `scale_fill_chanwe_d()` — discrete brand
  scales (any palette group, `reverse` supported);
  `scale_color_chanwe_c()` / `scale_fill_chanwe_c()` — named sequential
  gradients; `scale_color_chanwe_div()` / `scale_fill_chanwe_div()` —
  the diverging negative/neutral/positive scale.
- `chanwe_kbl()` — native Typst table generator for Quarto PDF reports,
  with `chanwe_col_signed()` for positive/negative value coloring.
- `chanwe_gt()`, `chanwe_reactable()`, `chanwe_highchart()` — the same
  header grammar (eyebrow / title / subtitle / mono caption), tables as
  v2 panes and signed-value coloring for HTML tables and interactive charts.
- `chanwe_load_fonts()` — registers the bundled brand fonts (Satoshi,
  Schibsted Grotesk, JetBrains Mono) with `systemfonts`.
- `chanwe_reporting_css()` — bundled SCSS for Quarto HTML output.
- `chanwe_brand_tokens()` and `chanwe_preview_palette()` — utilities.

## Quick Start

```r
library(chanwer)
library(ggplot2)
chanwe_load_fonts()

regions <- data.frame(
  region = c("Cuyo", "Pampeana", "NOA", "NEA", "Patagonia"),
  usd = c(412.1, 388.4, 251.9, 188.1, 166.0)
)

chanwe_bars(regions, "region", "usd", focus = "Cuyo") +
  labs(
    title = chanwe_title("Cuyo leads sales for the first time", eyebrow = "Ventas"),
    subtitle = "Sales by region, USD millions, 2025",
    caption = chanwe_caption("Fuente · ledger")
  )
```

The title states the claim, the subtitle what is measured, in what unit and
over what period, and the eyebrow the topic.

## CHANWE v2 (3.0.0)

chanwer follows the CHANWE v2 language (chanwe-brandbook
`brand/guidelines/brand-v2.md`, decisions Q3 and C1). Every value is read
from `chanwe_tokens` in `R/brand-tokens.R`, which chanwe-brandbook generates
from `brand/tokens/tokens.json` and syncs here: never edit it by hand, and
never write a hex in the package (the drift test fails).

**Orange is the one signal.** Mark the series that matters; everything else
goes on the slate ramp. Use the categorical palette only when no series is
the focus.

The builders apply the rule for you. By hand, the same rule is a focus scale
(`regions` is the data frame from the Quick Start):

```r
ggplot(regions, aes(region, usd, fill = region)) +
  geom_chanwe_col(width = 0.6) +          # 3px rounded ends, pill legend keys
  scale_fill_chanwe_focus("Cuyo") +       # Cuyo orange, the rest slate
  labs(title = "Sales by region", caption = chanwe_caption("Fuente · ledger")) +
  theme_chanwe(legend_position = "none")

peers <- data.frame(
  year = rep(2019:2025, 3),
  country = rep(c("Argentina", "Brasil", "Chile"), each = 7),
  value = c(100, 98, 88, 97, 102, 99, 104, 100, 97, 93, 98, 101, 104, 107, 100, 101, 95, 104, 106, 108, 110)
)
chanwe_lines(peers, "year", "value", "country", focus = "Argentina") +
  labs(title = chanwe_title("Argentina recovers last", eyebrow = "Actividad"),
       subtitle = "Activity index, 2019 = 100, annual")
```

Horizontal bars take `theme_chanwe(grid = "x")`. The caption is a mono
label; `caption_style = "stamp"` (or `options(chanwer.caption_style =
"stamp")` for every helper) brings back the 2.x orange stamp.

## ggplot2 Pattern

When no builder fits, this is the canonical pattern for a ChanWe chart drawn
by hand: one focus, the rest slate, the claim in the title.

```r
library(chanwer)
library(ggplot2)

fleet <- transform(mtcars, cyl = factor(cyl))

ggplot(fleet, aes(wt, mpg, color = cyl)) +
  geom_point(size = 2.4) +
  scale_color_chanwe_focus("4") +
  labs(
    title = chanwe_title("Four-cylinder cars are the lightest and go furthest", eyebrow = "Flota"),
    subtitle = "Miles per gallon against weight (1000 lbs), by cylinders",
    x = "Weight",
    y = "MPG",
    color = "Cylinders",
    caption = chanwe_caption("Fuente · Motor Trend, 1974")
  ) +
  theme_chanwe(bg_color = "slate")
```

The main decisions:

- `bg_color` picks the surface, all tokens: `"paper"`
  (default, `#F8FAFC`), `"white"`, `"sunken"` (`#F1F5F9`), `"slate"`
  (`#EBF0F6`), `"transparent"`, or any hex string. The grid is
  `plot.grid` (ink-fg at 25%) on every surface. The older `"metallic"`, `"white-ivory"` and `"gray"`
  still resolve (to paper, paper and slate).
- `chanwe_title(text, eyebrow = "...")` adds the eyebrow above the title:
  the obsidian band with an orange dot by default, or the orange dot and a
  slate mono label with `theme_chanwe(eyebrow_style = "dot")`. Plain titles
  need no helper.
- `has_subtitle = FALSE` tightens the header when there is no subtitle.
- `compact_title` / `header_line` / `plot_borders` fine-tune the header
  spacing, separator rule, and decorative frame lines.

### KPI scoreboard

`chanwe_kpi()` builds a scoreboard panel that sits between the subtitle
and the chart — a hero value with unit and date on the left, up to three
period metrics (WoW / MoM / YoY with ▲/▼ direction) on the right. Always
wrap it in `chanwe_subtitle()`:

```r
labs(
  subtitle = chanwe_subtitle(
    "Evolución de reservas internacionales brutas.",
    kpi = chanwe_kpi(
      num = "45,91", label = "USD MM", period = "05·MAY·2026",
      mtc1_num = "0,19%",  mtc1_label = "WoW", mtc1_direction = "+",
      mtc2_num = "3,29%",  mtc2_label = "MoM", mtc2_direction = "+",
      mtc3_num = "17,78%", mtc3_label = "YoY", mtc3_direction = "-"
    )
  )
)
```

### Color scales

Colors come from chanwe-brandbook `brand/tokens/tokens.json` through the
generated `chanwe_tokens` (`chanwe_palette("brand")` returns its colours). The brand manual assigns each
color family a role (green = positive, red = alert, ink = neutral
anchor…), and the scales are built on those roles:

```r
# A focus series (v2 rule C1): orange focus, slate context
scale_color_chanwe_focus("Argentina")

# Categorical, no focus — tokens.json `plot.categorical`
scale_color_chanwe_d()

# Ordinal series (S/M/L, funnel stages): a one-hue ramp group
scale_fill_chanwe_d(palette = "ramp_blue", reverse = TRUE)

# Sequential magnitude — named one-hue gradients, light → dark
scale_fill_chanwe_c(palette = "teal")
# available: orange (default), blue, indigo, teal, green, amber, red,
# purple (all from the series hues), mustard, ink

# Diverging polarity — red (negative) → neutral → green (positive);
# symmetric limits put zero on the neutral midpoint
deltas <- c(-3.2, 0.4, 5.1)
m <- max(abs(deltas))
scale_fill_chanwe_div(limits = c(-m, m))
```

Notes worth knowing when charting:

- The categorical slot order is `tokens.json` `plot.categorical`:
  the eight series hues — primary orange, blue, teal, indigo, purple,
  green, orange, red. The same hues tint the
  callouts, so a chart series and a callout speak the same colours.
- Red sits last on purpose: it is nearly the same colour as the primary
  (ΔE00 5.0), so the two only meet in an eight-series chart. The worst
  pair inside the first seven is blue vs indigo (ΔE00 15.3).
- For scatter, bubble, and map charts keep to **≤ 5 series**; fold the
  rest into "Other" or facet.
- The continuous ramps are built from the same hues (two tints, the
  hue, a dark pole). The old neon families (yellow, cyan, magenta) are
  not offered as ramps; they remain raw tokens.

### Signed colors — one pair everywhere

`chanwe_palette("signed")` carries the canonical positive / negative /
neutral: the brand's `kpi-green` / `kpi-red` and the slate `fg-muted`,
all of which pass WCAG 4.5:1 small-text contrast on **every brand
surface** (the raw `status-success` doesn't — bright green tops out at
2.7:1). The same
three hexes drive:

- the KPI scoreboard ▲/▼ arrows (`chanwe_kpi()`),
- table delta coloring (`chanwe_col_signed()` for `chanwe_kbl()`),
- the poles of `scale_*_chanwe_div()`,
- `chanwe_palette("semantic")` as `positive` / `negative` / `neutral`.

```r
chanwe_palette("signed")
#>  positive  negative   neutral
#> "#147705" "#CC1914" "#475569"
```

### Fonts

The brand trio, by the roles the CHANWE brand guide gives them:

| Role | Family | Where chanwer uses it |
|---|---|---|
| Text | **Satoshi** | subtitles, table text, chart body text |
| Titles and display | **Schibsted Grotesk** (600) | chart and table titles |
| Eyebrows, labels, metadata | **JetBrains Mono** | eyebrows, axis text and titles, legends, column labels, figures, captions |
| Editorial italics and numerals | Cormorant Garamond | KPI hero value, subtitle notes |

Inter is retired. The fonts ship with the package (`inst/fonts`, copied
from chanwe-brandbook `brand/fonts`), so nothing is downloaded and no system
install is needed. `theme_chanwe()` calls `chanwe_load_fonts()`
automatically; pass `path =` to register the same files from another folder
(the chanwe-report extension's `fonts/` uses the same names). A missing file
is reported with a warning, never skipped silently.
`theme_chanwe(base_family = "Inter")`, the old default, still works: it
warns and uses Satoshi.

For crisp output use a systemfonts-aware device:

```r
knitr::opts_chunk$set(dev = "ragg_png")
```

## Social and print templates

`chanwe_social_plot()` and `chanwe_social_table()` take long data (`date`,
`series`, `value`) and return a finished image: the orange tab, the header
(an optional mono eyebrow, the title that states the finding, the subtitle with
the measure, unit and period), the body, and a footer with the source after an
orange «FUENTE» pill and an optional site on the right. The header keeps to
25 % of the height; type is sized for a phone (at 1080 px wide the title is
52 px or more).

```r
d <- data.frame(
  date = rep(seq(as.Date("2024-01-01"), by = "month", length.out = 24), 2),
  series = rep(c("IPC", "N\u00facleo"), each = 24),
  value = c(seq(250, 30, length.out = 24), seq(260, 28, length.out = 24))
)
x <- chanwe_social_plot(
  d, title = "La inflaci\u00f3n baj\u00f3 al 30 %",
  subtitle = "IPC y n\u00facleo, variaci\u00f3n interanual, %",
  source = "INDEC, IPC", note = list(date = as.Date("2024-01-01"), text = "pico"),
  format = "portrait", style = "C", site = "radar.chanwe.ar"
)
chanwe_social_save(x, "inflacion.png")       # 2160 x 2700 PNG (scale = 2)
chanwe_social_save(chanwe_social_plot(d, "T\u00edtulo", "Subt\u00edtulo", "INDEC", format = "print"),
                   "inflacion.pdf")             # A4 vector PDF, fonts embedded
chanwe_social_formats()                       # the eight canvases
# the chart alone on a clear ground, for a chanwe-post piece on obsidian
g <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "dark", format = "graphic")
chanwe_social_save(g, "grafico.png")             # 3240 x 2160 PNG with alpha (scale = 3)
```

- **Formats**: `portrait` (1080 × 1350, default), `story` (1080 × 1920, the
  top 170 px and the bottom 200 px kept clear), `square` (1080 × 1080),
  `desktop` (1920 × 1080), `print` and `print_landscape` (A4, PDF), and for
  the transparent style only `graphic` (1080 × 720) and `graphic_wide`
  (1080 × 540), the chart box of a chanwe-post piece.
- **Styles**: `"C"` (default: an ink header band, white title), `"A"` (light
  ground, the chart on a white card), `"D"` (bare, no eyebrow), and two
  full-bleed grounds: `"obsidian"` (ink with the dot field) and `"orange"`
  (orange, everything in ink, the other series white).
- **Transparent** (Ale, 2026-12-12): `style = "transparent"` draws the chart
  alone on a clear ground for a social piece that carries its own ground,
  title and source: no card, band, tab, header or footer (`title`,
  `subtitle` and `source` may be `NULL`), no y axis and no gridlines; only
  the lines, the x axis, the last-value pill, and a vertical gradient under
  the focus line in its colour (35 % to nothing at the baseline). `tone` picks the colours
  for the ground: `"dark"` (default: obsidian, dusk or a photograph),
  `"light"` (the slate ground) or `"orange"` (everything white). The PNG has
  a real alpha channel; any screen format, not the A4 pages.
- **Axes**: y labels on their gridlines at the left edge, the unit only on the
  top one, 4 or 5 gridlines, a true minus; ticks under the baseline with years,
  quarters or months by the window.
- **Sharp files**: `chanwe_social_save()` writes PNGs at twice the format's
  size by default (`scale = 2`, a portrait at 2160 × 2700) with the same
  layout; `scale = 1` writes the format's own size. The transparent style
  defaults to `scale = 3` (`graphic` at 3240 × 2160); the fine dither of its
  area does not compress, so a line chart is about 0.5 to 1.1 MB (bars under
  0.1 MB).
- **Lines or bars**: `kind = "line"` (default) or `"bar"`: one series as slate
  bars with the last date orange, or two or three grouped by date (the focus
  orange); bars take at most 24 dates (36 on desktop and print). `"step"`
  draws a rate that holds until it changes (a policy rate). `signed = TRUE`
  colours one series of bars by sign over the zero line; `end_labels = TRUE`
  names each line with its last value at its end («Brent 95»), in place of
  the pill; `pill = "$1,6 billones"` writes the pill as given.
- **Grammar**: one orange focus series, the rest slate; each series named on
  its line (no legend); the last value in an ink pill with a halo dot; at most
  one italic note with a leader; Spanish numbers. Tables show the latest
  months (4 to 10 by format) and set each month's top value in ink.

## Typst Tables

`chanwe_kbl()` renders a data frame as a native Typst table — Schibsted
Grotesk title, Satoshi subtitle and text cells, JetBrains Mono column headers
and figures, thin slate divider rules. It emits a raw `{=typst}` block, so it works in
Quarto documents rendered with the `chanwe-report-typst` format.

````markdown
```{r}
chanwe_kbl(
  head(mtcars[, 1:5]),
  title = "Fleet summary",
  subtitle = "First six vehicles",
  eyebrow = "SECTION - FLEET",
  caption = "Source: mtcars",
  density = "spacious",
  bg = "paper"
)
```
````

Useful arguments:

- `density = "spacious"` (presentations) or `"compact"` (dense reports).
- `col_labels`, `col_aligns`, `col_widths`, `stub` for column control.
- `fmt` — named list of per-column formatting functions.
- `col_colors` — per-cell Typst color expressions. Color functions
  receive the **raw (pre-`fmt`) values**, so you can color by numeric
  sign while `fmt` renders the same column as text. For the standard
  treatment use `chanwe_col_signed()` (supports `threshold`, `flip`
  for smaller-is-better metrics, and NA → neutral):

  ```r
  regions <- data.frame(region = c("Cuyo", "Pampeana", "NOA"), delta = c(6.3, -4.4, 0.02))
  chanwe_kbl(
    regions,
    fmt = list(delta = function(x) sprintf("%+.1f%%", x)),
    col_colors = list(delta = chanwe_col_signed())
  )
  ```
- `n_total` / `total_fill` — trailing total rows with a heavier rule.
- `focus` — the name of the column that matters: an ink tab for its label,
  its values in bold on white. One per table.
- `style = "exhibit"` — the table alone, for a `.chanwe-exhibit` of
  `chanwe-report-typst` (see below).
- `highlight_cols` / `vlines` — column emphasis and vertical rules.

### A table in a report's exhibit

An exhibit already has its number, its title and its source, so the table
comes alone. The report format draws it; `focus` is optional:

````markdown
:::: {.chanwe-exhibit table="true" number="1.1" label="Prices" title="Inflation fell again" source="INDEC"}
```{r}
chanwe_kbl(prices, style = "exhibit", focus = "Current",
           col_widths = c("2fr", "1fr", "1fr"))
```
::::
````

## Quarto usage (HTML)

The recommended container for HTML reports is the `chanwe-brand-html`
format bundled under `_extensions/chanwe-brand/` (synced from the
`chanwe-brand` repo); `chanwer-showcase-html.qmd` is the reference. For a
plain `html` document, the package stylesheet gives the same accents:

```yaml
---
title: "ChanWe Report"
format:
  html:
    css:
      - !expr chanwer::chanwe_reporting_css()
execute:
  echo: false
---
```

The stylesheet enforces code blocks with a light background and orange
left rule, semantic callout headers, smaller muted captions, and orange
ToC/section-number accents. It also declares the brand web fonts (Satoshi,
Schibsted Grotesk, JetBrains Mono, Cormorant Garamond) from the WOFF2 files in
the package, with no font CDN, so the report looks the same offline.

### HTML tables and interactive charts

`chanwe_gt()`, `chanwe_reactable()` and `chanwe_highchart()` port the
`chanwe_kbl()` header grammar to HTML output. All three return the
underlying object (`gt_tbl`, `reactable` widget, `highchart` widget) so the
library's own verbs can be piped afterwards. The two widgets carry the
brand fonts as a local HTML dependency (`inst/fonts/web`); a `gt` table uses
the fonts its page loads (the `chanwe-brand-html` format or
`chanwe_reporting_css()`).

```r
df <- data.frame(
  metric = c("Revenue", "EBITDA", "Net income"),
  value = c(45.9, 12.3, 8.1),
  delta = c(12.4, -3.1, 5.8)
)

# Static table (gt): striped rows, thin stub/header rules, signed deltas
chanwe_gt(df,
  title = "Quarterly deltas", eyebrow = "TABLE · P&L",
  subtitle = "USD MM and change vs. plan.",
  caption = "Source · Internal ledger.",
  stub = "metric", signed = "delta"
) |>
  gt::fmt(columns = "delta", fns = function(x) sprintf("%+.1f%%", x))

# Interactive table (reactable): same header, ink current page, orange hover
chanwe_reactable(df,
  title = "Quarterly deltas", eyebrow = "TABLE · P&L",
  caption = "Source · Internal ledger.",
  signed = "delta", defaultPageSize = 10
)

# Interactive chart (highcharter): header block, ink tooltip, no menu
highcharter::hchart(mtcars, "scatter",
  highcharter::hcaes(x = wt, y = mpg, group = cyl)
) |>
  chanwe_highchart(
    title = "Fleet overview", eyebrow = "SECTION · EFFICIENCY",
    subtitle = "Weight against fuel economy.",
    caption = "Source · Motor Trend, 1974."
  )
```

`signed` columns are coloured by valence with the canonical signed tokens;
pass `smaller_is_better = TRUE` for metrics where a negative delta is good.

For Typst/PDF output, use PNG-backed plot rendering for consistent font
handling:

```yaml
execute:
  dev: ragg_png
  fig-format: png
```

## Brand Tokens & Palette Groups

Every color ships as a named token. `chanwe_palette()` with no argument
returns everything; pass a group name for one subset, and
`chanwe_preview_palette()` draws a swatch grid of any group:

```r
tokens <- chanwe_brand_tokens()
str(tokens, max.level = 2)

chanwe_palette("signed")            # positive / negative / neutral
chanwe_preview_palette("chart")     # swatch grid of any group below
```

| Group | Contents |
|---|---|
| `chart` | the categorical 8, `tokens.json` `plot.categorical` |
| `slate` | the `plot.slate` ramp (dark to light) for the context series |
| `focus` | the focus orange followed by the slate ramp |
| `signed` | canonical positive / negative / neutral |
| `semantic` | foreground, background, primary, success, danger, positive, … |
| `brand` | the full palette of chanwe-brandbook `tokens.json` |
| `core` | brand anchors (orange, black, white, pure white, gray, silver) |
| `ramp_blue` … `ramp_purple` | the series-hue ramps (blue, indigo, teal, green, amber, red, purple) for ordinal series |
| `p15_coral` … `p15_ink` | eleven 5-shade legacy family ramps, each rebuilt from one brand token |
| `p13_orange`, `p13_gray` | 10-step legacy ramps from `primary` and `ink` |
| `p14_accents` | strong/soft pairs: the palette's status and neon pairs |
| `mb_orange`, `mb_dark` | the p13 ramps on a 100–950 scale |

The legacy groups keep their names and lengths, but since 2.6.0 none of them
carries an off-palette or retired value (the old `#E94B2B` orange and
`#101010` black are gone); see `?chanwe_palette`. Prefer `chart` and the
`ramp_*` groups for new charts.

Runnable end-to-end demos of every group and scale live in
[inst/examples/display_color_palettes.R](inst/examples/display_color_palettes.R),
and the core chart + KPI + table combo in
[inst/examples/display_core_components.R](inst/examples/display_core_components.R).

## Development

```r
devtools::document()   # regenerate man/ and NAMESPACE
devtools::test()       # run the test suite
devtools::check()      # full R CMD check
```

## License

MIT

## Chanwe dependencies

### Chanwe brand extension

**Current use:** This repository is the source package for Chanwe-styled R output; it does not consume the Chanwe Quarto extension bundle. Downstream Quarto projects can install that bundle from a sibling checkout:

```bash
quarto add ../chanwe-brand
```

Update a clean downstream installation with:

```bash
git -C ../chanwe-brand pull --ff-only
quarto add ../chanwe-brand
```

`quarto add` replaces files under `_extensions/chanwe-*`; preserve project-specific extension changes before updating.

### `chanwer` R package

**Current use:** This is the source repository for `chanwer`, which provides Chanwe plotting, table, and reporting helpers.

Install or update the published GitHub package from R:

```r
if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")
pak::pak("chanwe-ar/chanwer")
```

For local development in this repository, run `devtools::install(".")`.

## Versioning and releases

chanwer is a versioned asset of the CHANWE suite: CHANWE Espacios (desktop, and later mobile) ships a pinned
release of it in its downloads menu. A change reaches people only through a release.

- Versions are `vMAJOR.MINOR.PATCH`, the same as `Version:` in `DESCRIPTION`: PATCH for fixes, MINOR for new
  functions or changed defaults, MAJOR when an exported function or argument is removed or renamed.
- Record every change at the top of `NEWS.md` under `# chanwer (development version)`.
- To release, on an up-to-date `main`: rename that heading to `# chanwer X.Y.Z`, set `Version: X.Y.Z`, merge that,
  then run `scripts/release.sh X.Y.Z`. It tags `vX.Y.Z-r2` and publishes a release on Forgejo (`tea release create`,
  where the desktop app downloads it; needs `tea` logged in and `jq`) and its copy on GitHub, with `chanwer-vX.Y.Z.zip`
  (the package source with `.Rbuildignore` applied; `remotes::install_local()` installs it), each zip's `.sha256` and the notes.
- Never move or delete a published tag or release; fix forward with a new version.
- Then raise the pin in chanwe-desktop-app `components.lock.json`; the next desktop release carries it.
