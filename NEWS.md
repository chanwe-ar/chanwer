# chanwer (development version)

- **The column that matters** (Ale, 2027-01-01): `focus = "Actual"` marks one column of a table, its label on an ink
  tab and its values in bold on white (on slate when the table is white). The same argument in `chanwe_kbl()`,
  `chanwe_gt()` and `chanwe_reactable()`; it is a name in the data, and one that is not there stops with the list of
  columns. Nothing is marked by default, and no table drawn before changes.
- **The table of a report's exhibit**: `chanwe_kbl(style = "exhibit")` writes a call to the report format's own table
  (`chanwe-exhibit-table`), for a `.chanwe-exhibit` with `table="true"`: sentence-case labels in Satoshi, each over
  its own ink line, hairline rows. The exhibit carries the number, the title and the source, so `title`, `source` and
  the rest of a frame are an error there. `n_total = 1` sets the last row as the total. It needs chanwe-brand 0.17.0.
- **A cell of `chanwe_kbl()` is always text**: `//` no longer swallows the rest of its row, a cell that starts with
  `- `, `+ `, `= `, `/ ` or `1. ` is not a list or a heading, `2020-?` keeps its question mark, `~` is a tilde, a line
  break stays one, and a million is `1000000`, not `1e+06`. In an exhibit a missing value is a dash, and a table with
  no rows, a list column, widths or alignments that do not match its columns, or a `focus` that is there twice stops
  and says what to change.

# chanwer 0.9.0

- **The numbering restarts at 0.9.0** (Ale, 2026-12-13): every CHANWE app, library and package now counts from
  0.9.0 on a new release line. The same package as 3.8.0; its release is tagged `v0.9.0-r2` (the first line's tags,
  up to `v3.8.0`, stay as history) and its files keep `v0.9.0`. A consumer that asks for `chanwer (>= 3.x)` asks
  for `(>= 0.9.0)` now.
- `chanwe_highchart()`'s example builds its points with base R: highcharter no longer exports `list_parse2()`, and
  the example stopped `R CMD check`.

# chanwer 3.8.0

- **The transparent chart draws no shadow** (Ale, 2026-12-12: «el gráfico quedó medio raro, sacá la sombra»): the
  soft shadow under the lines, the dots and the bars is gone, with its code; the series sit directly on the ground.
  The sharpness (3 pixels per unit) and the dithered area stay. The mentions of the shadow below are history.
- **The transparent chart, fine-tuned** (a review of 2026-12-12; nothing that drew correctly changes its look). An
  all-negative line near zero keeps its x axis (the top trim pushed the zero line out of the image). An end label
  wider than 60 % of the chart, or a `pill` text wider than the chart, stops with a message that says what to shorten
  (the first crashed inside `findInterval()`, the second was cut at the image's edge). A single point is labelled
  with its own month and its tick sits under the dot, and the build no longer prints ggplot2's «only one
  observation». The line shadows lie under the x axis, as the bars' do, so the axis stays white where a line rests
  on it. The area's dither is one raster row per device pixel at the default scale of 3 (it was 1.5 pixels a row,
  so rows came out one or two pixels tall); the file grows about 20 %: a line chart is 0.5 to 1.1 MB, since the
  dither does not compress (bars, which take no area, under 0.1 MB). `tone` is checked only for
  `style = "transparent"`, as documented; `pill = TRUE` is the default pill and a blank string hides it. The
  shadow's and the area's numbers are named in `.cws_fx`, and the pill legend and the pill are one helper each (28
  renders byte-identical before and after).
- **A transparent chart for social pieces** (Ale, 2026-12-12): `chanwe_social_plot(style = "transparent")` (and
  `chanwe_social_table()`) draws the chart alone on a clear ground, for a piece that carries its own ground, title
  and source (chanwe-post's `graphic`, Instagram, LinkedIn): no card, outline, band, tab, eyebrow, title, subtitle or
  source (`title`, `subtitle` and `source` may be `NULL`); only the lines, the x axis and the
  last-value pill, with a vertical gradient under the focus line in its colour, from 35 % at the top of the area to
  nothing at the baseline (bars take none). A new `tone` picks the colours for the ground: `"dark"` (default; on
  obsidian, the dusk or a photograph: the orange focus, the dark theme's light slates and text), `"light"` (on the
  slate ground: the orange focus, slate text) or `"orange"` (on the brand orange: everything white). There is no
  ground halo under the focus line, since the ground is unknown.
  `chanwe_social_save()` writes the PNG with a real alpha channel.
- **The transparent chart keeps the x axis alone** (Ale, 2026-12-12: «it is removing the y axis and horizontal lines
  only»): no gridlines, no y axis and no y labels (the last-value pill carries the value and its unit). The x axis
  (baseline, ticks and date labels) is at full contrast in one ink per tone, so it reads on a photograph too: white
  on dark and on orange, `fg-muted` on light. Bars take the same. The framed styles are unchanged.
- **The transparent chart sits close to its number** (Ale, 2026-12-12: «the plots should be closer to the main big
  number»): with no top label to keep room for, the data's top sits just under the image's top, with only the room
  the last-value pill (bars) or the last dot (lines) needs, in every format. On orange, a single series' bars are
  white at 55 % so its last bar, white, stands out.
- **The transparent chart is sharp and lifted** (Ale, 2026-12-12: «the plot in the heart of the post has to be super
  sharp, with a subtle shadow effect»): `chanwe_social_save()` writes it at 3 pixels per unit by default (`graphic`
  at 3240 × 2160, every size scaled, the layout the same; the other styles keep 2), so it stays crisp when a piece
  scales it down. Its series sit on a soft shadow a few pixels down (eight widening layers at about 3 % each; black
  on dark, ink on light and orange), and the area under the focus line is a dithered fade, which shows no bands.
- **Gallery polish** (Ale, 2026-12-12): the area under a step follows the steps (it took the diagonals between
  them); `pill = FALSE` (or `""`) draws no pill when the piece already says the number (the end dot and the
  highlighted last bar stay, and bars keep no room above the tallest one); on dark the second series is white at
  85 % (line and end label), so it reads on a photograph.
- **Steps, signed bars, end labels and a pill text** for `chanwe_social_plot()` (Ale, 2026-12-12, the chart
  gallery): `kind = "step"` holds each value until the next date (a policy rate); `signed = TRUE` colours one
  series of bars by sign over the zero line, `kpi-green` up and `kpi-red` down (the dark theme's `signal-ok` and
  `signal-fail` on dark, white and ink on orange); `end_labels = TRUE` writes each line's name and last value at its
  end («Brent 95», «WTI 89») in its colour, in place of the pill; `pill` writes the pill's text as given
  («$1,6 billones», «4,14%»).
- Two formats for the chart alone, which take only the transparent style: `graphic` (1080 × 720, 3:2) and
  `graphic_wide` (1080 × 540, 2:1), sized for chanwe-post's graphic box (about 980 px wide, 430–600 px tall) with
  the type a step above the phone formats. The transparent style also draws on `portrait`, `story`, `square` and
  `desktop`, the chart filling the canvas inside the margins and the story's reserved zones; not on the A4 pages.
- The last-value pill moves up or down the right edge, half a gap at a time, then beside the dot shifted up or down,
  when the line crosses all three of the near spots (a jagged series near its end), until it clears the line;
  `x$pill_clear` says how far it sits from the lines.

# chanwer 3.7.0

- **Templates for social media, screens and print** (Radar Task 311, decisions D145–D151): `chanwe_social_plot()`
  and `chanwe_social_table()` draw dated series or the latest months of a few series as a finished image in the
  Chanwe frame: an orange tab, a header that states the finding (an optional mono eyebrow, a title in one or two
  balanced lines with a no-break space before «%», the subtitle), the chart or table, and a footer (a hairline, the
  source after an orange «FUENTE» pill, an optional `site` in mono on the right). Six formats
  (`chanwe_social_formats()`): `portrait` 1080 × 1350 (default), `story` 1080 × 1920 (top 170 px and bottom 200 px
  kept clear for Instagram), `square` 1080 × 1080, `desktop` 1920 × 1080, and the A4 pages `print` and
  `print_landscape`; three styles: `C` (default, an ink header band), `A` (a white card on a light ground), `D`
  (bare). The header keeps to 25 % of the height (the title shrinks, then the subtitle, and a warning says when it
  still does not fit). Plots: one orange focus, the others slate, each series named where its name clears the
  lines, the last value in an ink pill with a halo dot, at most one italic note with a leader, Spanish numbers,
  months as `oct-26` or years. Tables: rows are series, columns the latest months (4 to 10 by format), each
  month's top (or bottom) value in ink with white bold figures. `chanwe_social_save()` writes a PNG at the exact
  pixel size through ragg, or a vector A4 PDF with the brand fonts embedded (the `chanwe_save()` route).
- **Bars in the social templates**: `chanwe_social_plot(kind = "bar")` (`"line"` stays the default) draws bars in the
  chanwer bar grammar (`geom_chanwe_col()`, the value end rounded, negative values below the zero line). One series
  is slate with its last date orange and that value in the ink pill; two or three series are grouped by date, the
  focus orange and the others slate, each named over one of its bars where the name clears every bar, or, when the
  names cannot all sit clear, in a pill legend under the header (`x$legend` says which). The note marks the focus
  bar of its date. More than three series, or more than 24 dates (36 on `desktop` and the A4 pages), is an error
  that points to `kind = "line"`.
- The line templates name each series at least 0.6 × the name's height clear of every line (its own included), in
  the most open spot beside its line; a table shows a value that rounds to zero as «0,0», never «-0,0».
- **Two full-bleed styles** (D152, Ale 2026-12-09): `style = "obsidian"` (ink from edge to edge with the brand's dot
  field fading from the top right and a sheen at the top, dark-theme text, light slates for the other series, a white
  value pill with ink figures, table tiles on the dark canvas) and `style = "orange"` («naranja a sangre», as the
  report's primary inset: the brand orange from edge to edge; every text, the focus line and bar, the value pill and
  the «FUENTE» pill white, under the decided white-on-orange exception; the other series in ink; a very light white
  gloss from the top-right corner, at most 10 %).
- **Sharper, clearer axes** in every style and format (The Economist / FT / Datawrapper conventions): the chart runs
  the full width; y labels sit on their gridline at the left edge, the unit only on the top one, on a knockout of
  the ground only where a line passes under; 4 or 5 gridlines on a nice step, the top one just above the data, zero
  included when the data cross it or sit near it, a true minus «−2»; gridlines 2 px and the baseline 3 px, snapped
  to whole pixels; ticks under the baseline with centred x labels (the end ones kept inside): years over three
  years, every 3 or 6 months with the year on January up to three, months below, at most about 6 on phones. Lines:
  the focus about 6 px over a halo of the ground, the others about 4 px, round ends; the value pill and the last dot
  kept inside the right edge; a bar chart starts right of the y labels.
- `chanwe_social_save(scale = 2)`: PNGs are written at twice the format's size by default (a portrait at
  2160 × 2700) with the layout unchanged; `scale = 1` keeps the format's own size. PDFs are unchanged.

- Releases are made on Forgejo (block B, Ale 2026-12-09: the desktop app downloads every component from a Forgejo release): `scripts/release.sh` makes the release on `git.chanwe.ar` with `tea release create` (the notes, `chanwer-vX.Y.Z.zip`, `chanwer-catalogue-vX.Y.Z.zip` and, new, each zip's `.sha256`), checks every file is there, then makes the GitHub copy. A failed Forgejo step stops the release.
- Moved to Forgejo (2026-12-09): the original is `git.chanwe.ar/chanwe-ar/chanwer`, GitHub keeps a read-only copy; pull requests run `.forgejo/workflows/gate.yml` (`R CMD check`). `scripts/release.sh` waits for the tag to reach GitHub, then makes the release there (`-R chanwe-ar/chanwer`).

# chanwer 3.6.0

- **Fix: `chanwe_figure()` draws a plot themed with the default `theme_chanwe()`** on ggplot2 4 (S7): the frame set
  the plot's backgrounds with `element_rect()`, which ggplot2 4 refuses to merge into the pane's
  `element_chanwe_surface` («Only elements of the same class can be merged»), so only the header drew. A test draws
  full figures with every theme surface.
- **ggplot2 4.0.0 or later** (was 3.5.0): on 3.5.0 `geom_chanwe_col()` ignored its `width` and the snapshot tests
  drew differently, so 3.5.0 never really worked; 4.0.0 is the minimum the package is tested on. Layers that
  `chanwe_timeseries()` names are named by hand, so they read the same on both.

- **Series over time on a period axis** (for Radar Macro's report figures, Radar Task 243): `chanwe_timeseries()`
  draws dated series on a day, month, quarter, half-year or year axis: lines, bars and areas in one chart, a second
  axis aligned on zero (the plot's `"chanwe_secondary"` attribute reads its values back), bars stacked from the first
  series up, every point of a half-yearly line marked, a dotted forecast companion of the same colour (`forecast =`),
  the focus series' last value in the ink pill, names in the legend or at the end of each line. Its pieces stand
  alone: `scale_x_chanwe_period()`, `breaks_chanwe_period()` (a daily axis ticks by the web kit's rule: months up to a
  year, quarters up to three, years beyond), `label_chanwe_period()` (`jun-25`, `T2-25`, `S1-25`, `2025`; English
  `Q2-25`, `H1-25`) and `chanwe_period_date()` (`"2026-S2"`, `"2026-Q4"`, `"2026-11"` → the first day).
- **The annotation layer for time**: `annotate_chanwe_event()` (a dashed rule and its name), `annotate_chanwe_hline()`
  (a reference level) and `annotate_chanwe_break()` (a dotted hairline where a series breaks).
- **Numbers as the web kit prints them**: `chanwe_format_number()` and `label_chanwe_number()` give
  `Intl.NumberFormat("es-AR", { maximumFractionDigits: 2 })`'s output exactly: decimal comma, thousands dot, up to two
  decimals rounded half away from zero on the shortest decimal form, `-0` as the kit prints it, a suffix such as
  `" %"` or `" p.p."`.
- **`chanwe_save()` embeds the brand fonts**: an SVG carries them inside (WOFF2 data URIs; `embed_fonts = FALSE` to
  leave them out), and a PDF is that SVG set by Typst (`typst`, or Quarto's `quarto typst`) with the package's fonts,
  so the text stays text and `pdffonts` lists Satoshi, Schibsted Grotesk and JetBrains Mono as embedded. Before, the
  PDF went through cairo, which needs XQuartz on macOS and uses the system's fonts; that is now the fallback when no
  Typst is found. `base64enc` joins Suggests.
- **A second axis on the first one's grid**: the right series are scaled by a round factor (1, 2, 2.5 or 5 times a
  power of ten) and the right axis' ticks are derived from the left's, so both read on the same grid lines.
- **The frame writes the glyphs Satoshi has**: an ordinal «º» in the subtitle, the source or the ID prints as «°», a
  no-break space as a space. Satoshi has neither, and Typst's SVG text set the whole line in another font
  (DIN Condensed on macOS) when one glyph was missing.
- **The pill legend wraps**: keys that do not fit the figure's width go on more pills, one per row (a seven-series
  contribution chart ran past the frame), and a pill is as wide as its keys (one key's pill was 6pt short).
- The catalogue (`scripts/export-catalogue.R`) gains `chanwe_timeseries()` in two styles, `lines` and `combo`.

# chanwer 3.5.0

- Brand copies from chanwe-brandbook (D-0062, 2026-11-23): the tokens gain `signal-{ok,warn,fail,plan}` and their `-bg` washes (light and dark), for screens that show a live system's state; nothing else changes.

# chanwer 3.4.1

- **The catalogue for the brand library**: `scripts/export-catalogue.R <out>` writes `chanwer-catalogue.json` (one
  entry per builder and style: the need and when not to use it in Spanish and English, the R call, the header it is
  shown with, the interactive twin, the image) and `images/<builder>-<style>.png` at 1200 px (2x), from the same demo
  data as `chanwer-catalogue.qmd`. `scripts/release.sh` runs it and attaches `chanwer-catalogue-vX.Y.Z.zip` to every
  release, which chanwe-brandbook's «Visualizaciones de papel» page pulls.
- Fix: the waterfall's and the histogram's value pills and `chanwe_level_change()` no longer raise ggplot2 4
  deprecation warnings (`label.size`, `d$.x` inside `aes()`).

# chanwer 3.4.0

- **Interactive builders** that mimic the paper ones on highcharter: `chanwe_hc_bars()` (`"labelled"`,
  `"ranking"`), `chanwe_hc_lines()` (`"direct"`, `"spaghetti"`; names at the end of each line, spread when they
  crowd), `chanwe_hc_area()` (the fading gradient and the last value in an ink pill), `chanwe_hc_scatter()`
  (`"named"`, `"trend"`), `chanwe_hc_heatmap()` (signed, symmetric) and `chanwe_hc_stack()` (`"stacked"`,
  `"share"`). The same focus, slate ramp, mono labels and Spanish numbers and months as on paper; the header from
  `chanwe_highchart()`.
- **Docs in Spanish and English** (`docs/es`, `docs/en`): `start_here.md`, `guide.md` (which builder for which
  need, paper and interactive, and how to release) and `data-tree.md` (hub tokens → package → chart).

- **The showcases and the README use the builders.** The chart forms and scale examples the catalogue
  marked failing or partly right (categorical bars with no focus, the orange area, overlapping density
  fills, unlabelled ordinal and diverging bars, a line coloured by a third variable) are rewritten with
  `chanwe_stack()`, `chanwe_lines()`, `chanwe_area()`, `chanwe_density()`, `chanwe_dots()`,
  `chanwe_bars()` and `chanwe_multiples()`, with titles that state the claim. The README's examples
  define their data and run as written (its second example used an undefined `sales`).
- **Fix: `chanwe_kbl()` headers compile again** with chanwe-brand 3.8.0, whose `chanwe-eyebrow` no
  longer takes `with-rule`; the table eyebrow is now the report's own (orange dot, slate label).
- **`annotate_chanwe_ends()` spreads crowded labels** (`gap =`, 6 % of the y range): two series that end
  close no longer print their names on top of each other.
- Fix: the `annotate_chanwe_main()` example runs without ggplot2 attached.
- **The HTML eyebrow is the report's**: `chanwe_gt()`, `chanwe_reactable()` and `chanwe_highchart()` draw
  an orange dot and a slate mono label (they kept the 2.x orange rule and orange text).
- **`chanwe_gt()`**: spanners are mono labels on the tint (they rendered as an empty white cell), group
  headings sit on the 16px inset, and `gt::data_color()` fills survive (the flat-rows rule painted every
  cell transparent).
- **`chanwe_highchart()`**: the line width and hidden markers apply to line, spline and area series only
  (scatters were drawn as joined lines without points); scatter points take `plot.point-size`; a colour
  axis that spans zero gets the signed poles (red, white, green) instead of Highcharts' blue and red.
- `chanwe_scatter()` names in the right third of the panel read leftwards, so they stay inside;
  `chanwe_multiples()` labels dates with `label_chanwe_month()` (Spanish months).

- **Chart builders** (Ale's picks, round 6, 2026-11-19), each with its look decided once and
  `style =` for the alternatives he kept: `chanwe_bars()` (`"labelled"` by default, `"ranking"`,
  `"lollipop"`), `chanwe_lines()` (`"direct"` labels by default, `"spaghetti"`), `chanwe_area()` (the
  line over a gradient that fades to the axis), `chanwe_heatmap()` (today's tiles, `labels = TRUE` for
  the values) and `chanwe_density()` (`"gradient"` outlines by default, `"outline"`).
- **The chart catalogue** (Ale's picks, round 7): `chanwe_dots()` (`"values"`, `"range"`),
  `chanwe_dumbbell()`, `chanwe_slope()`, `chanwe_scatter()` (`"named"`, `"trend"`, `"bubble"`),
  `chanwe_waterfall()` (`"signed"` in pastel green and red, `"totals"`), `chanwe_stack()` (`"stacked"`,
  `"share"`, `"grouped"`), `chanwe_histogram()` (`"median"`, `"split"`), `chanwe_spread()` (`"box"`,
  `"violin"`), `chanwe_bump()`, `chanwe_multiples()`, `chanwe_bullet()` and `chanwe_whole()` (`"bar"`,
  `"donut"`, `"waffle"`, `"treemap"`, a squarified layout with no dependency).
- `chanwe_forecast()` (`"fan"`, nested pastel bands, by default; `"zone"`, the projection period shaded with
  its range as a band) and `chanwe_level_change()` (`"change"` lollipops by default, `"panels"`, `"strip"`;
  never a second axis) (Ale, round 8).
- `chanwer-catalogue.qmd` / `.pdf`: every builder in every style, and the 85 plots of the showcases, the
  README, `inst/examples` and the chanwe-brand examples checked against the grammar (14 comply, 48 partly,
  13 fail, 10 are palette swatches), with the builder that replaces each.
- The bundled `_extensions/` are chanwe-brand 3.8.0 (white text on obsidian, the research cover's ledger,
  the timeline agenda).
- Names and axis labels are visible but quiet (Ale, 2026-11-19): the end labels of
  `annotate_chanwe_ends()` and every builder's names are slate mono, never the series colour.
- `theme_chanwe(eyebrow_style = "dot")`: the brand eyebrow, an orange dot and the label in slate, no
  band. The band stays the default.
- Text on the obsidian band is white (chanwe-brand 3.8.0), not `rule-cool`.
- **Aligned with chanwe-brand 3.8.0:** the figure and table frames' numeral is Schibsted Grotesk (it was
  Instrument Serif); the eyebrow label is slate (`fg-muted` on paper, `rule-cool` on obsidian) instead of
  orange or ink, and text on the dark header is white; `chanwe_reporting_css()` draws callouts as v2 panes
  (hairline, pane radius, a dot in the role colour before a mono label; no tinted title row, no coloured
  border) and code blocks on `ink-light` without the orange side bar; the radii are v2 (16 and 12px).
- **Brand tokens synced from chanwe-brandbook**: `favorite`, and the `callout`, `eyebrow`, `code`,
  `syntax` and `dots` groups.
- **Brand tokens from chanwe-brandbook 2.0.1**: `fg-subtle` is darker (#8A94A6 → #5B6677), and new
  `layout` (`shell-bar`) and `state` (`primary-hover`, `primary-pressed`) groups. The hub file moved to
  `brand/ui/tokens/tokens.json`; the drift test and `R/palette.R` name the new path.

# chanwer 3.3.0

- **Quieter frame type** (Ale, 2026-11-08): in `chanwe_figure()` the title is 20%
  smaller (10 → 8 design units) and the subtitle 23% smaller (6 → 4.6); the footer
  (source, ID) is set at the subtitle's size in Satoshi Light, sentence case, instead
  of tracked mono capitals. The editorial style follows (title 11 → 8.8, subtitle
  6.2 → 4.8, footer 4.8 light). `chanwe_kbl()` frames match: title 11 → 9.5pt,
  subtitle 7 → 6pt, footer 6pt light.
- **KPI below the title** (Ale, 2026-11-08): the KPI figure is 7 design units in every
  placement (pane, row, strip, rail, editorial), smaller than the 8-unit title, and
  shares one centre line with its unit and pills. The row under the title has no pane
  of its own and starts on the title's left edge; the rail starts there too.
- **Title nearer the band:** the gap between header A's obsidian band and the title
  drops from 6.5 to 4 units.
- **Lighter tables:** `chanwe_kbl()` cells 7 → 6.3pt and column labels 5.5 → 5pt;
  row hairlines 0.4 → 0.3pt, header and closing rules 0.5 → 0.4pt; the total rule is
  0.5pt `fg-muted` instead of 0.75pt obsidian. The pane's radius stays on the 7pt
  reference so table corners keep matching the figure frame.

# chanwer 3.2.0

## The figure frame and the editorial layer

* `chanwe_figure()` draws a ggplot inside the Chanwe figure frame: a header card
  (`header = "A"` the obsidian band, `"C"` the numeral, `"D"` two columns,
  `"dark"`; `header_fill = "tint"` or `"none"`), an optional KPI (`kpi_position =
  "pane"`, `"strip"` or `"rail"`), a legend (`"pill"`, `"header"`, `"none"`) and a
  footer (`"rule"` or `"tint"`) with the source and the ID, on a `"simple"`,
  `"shadow"` or no frame. One composition rule lays out every header: two columns,
  the right one only when it holds something, the KPI pane moving to a row when the
  title needs the width. The header carries a `tag` (section, series); the ID lives
  only in the footer. `style = "editorial"` draws the review's alternative: an ink
  rule with the orange tab, a hanging numeral, the KPI as plain type, a footer rule.
  The frame scales with the figure's width. `chanwe_save()` writes it (or any ggplot)
  to PNG, PDF or SVG.
* The editorial layer, as ggplot layers: `annotate_chanwe_main()` (the main mark's
  halo and value), `annotate_chanwe_ends()` (direct labels at the end of each
  series), `annotate_chanwe_gap()` (the shaded, named gap between two series),
  `annotate_chanwe_note()` (an italic note with a leader) and
  `annotate_chanwe_reference()` (a median or average on a ranking).
  `label_chanwe_month()` labels dates as `jun-25`.
* `chanwe_kbl()` takes the same frame: `header`, `header_fill`, `tag`, `numeral`,
  `footer`, `source`, `id` and `frame`; and `total_style` (`"ink"`, `"tint"`,
  `"band"`) and `delta_style` (`"pill"`, `"arrow"`, `"bar"`) for signed columns.
* `chanwer-options.qmd` holds the five rounds of options these came from.
* The bundled `_extensions/` are chanwe-brand 3.4.0 (edge-to-edge running rules, the
  KPI tiles as one pane with signed pills); the showcases were re-rendered.

* The chart's frame (Ale, 2026-11-07): the eyebrow sits on an obsidian band across
  the header, with `chanwe_title(stamp = )` at its right (`eyebrow_style = "rule"`
  keeps the short rule); the plot's surface is a pane with the `pane` radius and
  the `rule` hairline (`pane = FALSE` to drop it; `plot_padding` now 14); the
  legend is one hairline pill around every entry; with a KPI pane the header
  splits into two columns (title and subtitle at the left, the pane from the
  title's top at the right); the footer's stamp sits in a flat white pill. On
  ggplot2 4.0 the pane is an S7 subclass of `element_rect` (S7 in Suggests),
  since 4.0 drops a plot background that is not one; the footer's text is a
  step smaller.
* `chanwe_kbl()`: a signed column (`chanwe_col_signed()`) renders as pills, like the
  KPI pane's variations; the total row opens with a 0.75pt ink rule and sets its
  figures in the medium weight instead of a tint fill (`total_fill` now defaults to
  `FALSE`); `density = "compact"` is compact: 6.5pt body, 3.4pt row inset.
* The chart header, option A (Ale, 2026-11-07): `chanwe_kpi()` draws a slate pane at
  the right of the header, with the unit and date as a label, the value in Schibsted
  Grotesk and the variations as green and red pills; the serif value and the
  right-anchored columns are gone. The legend is centred under the plot. The footer
  has its rule back, with more air: `chanwe_caption()` reads a leading `Fuente ·` /
  `Source:` in the subtle tone and takes a `stamp` for a right-aligned mono line
  (`CHW · BCRA · 05 MAY 2026`). The x-axis title is centred.
# chanwer 3.1.0

* Footers read as one language (with chanwe-brand). The plot caption is one quiet
  mono line under the panel, without the hairline over it; `plot_borders` draws a
  real line instead of a row of box-drawing characters. `chanwe_highchart()` loses
  its caption rule too. Palette swatches are rounded panes.
* `theme_chanwe(header_line = )` now defaults to `FALSE`: the rule under the
  subtitle stacked against the first gridline. The eyebrow's short rule is a real
  orange line.
* `chanwe_kbl()` titles keep the display tracking.
* The bundled `_extensions/` are chanwe-brand 3.3.0 (the v2 covers and inserts, one
  footer language); the showcases were re-rendered
  with them. They are not part of the package.

# chanwer 3.0.1

* The KPI hero value (and every Cormorant Garamond run) is set in lining
  figures: `chanwe_load_fonts()` registers the family with
  `font_feature(numbers = "lining")`. The old-style 3, 4, 5, 7 and 9 hung
  below the baseline, so a value like "45,91" looked uneven. Same fix as the
  HTML heading numerals in chanwe-brand (2026-11-05).
* `chanwer-showcase-pdf.qmd` declares `brand: false`. Quarto was stamping the
  brand logo on every body page, over the section headings above the tables
  and figures; the showcase was re-rendered.

# chanwer 3.0.0

chanwer follows CHANWE v2 (chanwe-brandbook `brand/guidelines/brand-v2.md`;
the brand-v2 unification plan, phase 8, decisions Q3 with colour rule C1 and
Q5). Charts and tables change look, so this is a major release; no exported
function or argument was removed or renamed.

## Tokens (T8.1)

* Every colour, size and radius is read from `chanwe_tokens`
  (`R/brand-tokens.R`), which chanwe-brandbook generates from
  `brand/tokens/tokens.json` (kit 0.97.0) and syncs into chanwer. The hand
  mirror `.chanwe_brand_colors` table in `R/palette.R` is gone; the legacy
  groups (`p13`, `p14`, `p15`, `mb`, `typst-*`, `brand-*`) are built from
  token names, and `.chanwe_surfaces` reads the surface tokens.
* New drift test (`tests/testthat/test-token-drift.R`): it fails when any
  string literal hex in the package source is not a token, when the `brand`
  group differs from the generated colours, or when a colour the package
  hands out is not a token or a tint built from one.
* `chanwe_palette("brand")` is the generated colour list (adds `canvas` and
  `pane`). New groups: `"slate"` (`plot.slate`, dark to light) and
  `"focus"` (the focus orange plus the slate ramp). `chanwe_palette("all")`
  adds `plot-focus`, `plot-grid`, `plot-axis-text`, `plot-title`,
  `plot-background`, `tint` (ink at 7%) and `slate-1` to `slate-5`.
* **Changed default:** the categorical `"chart"` palette is `tokens.json`
  `plot.categorical`: primary, blue, teal, indigo, purple, green, orange, red
  (2.x: primary, blue, green, indigo, orange, teal, purple, red).
* `chanwe_brand_tokens()`: v2 radii (`radius_small` 8, `radius_base` 12,
  `radius_large` 16, new `radius_pill` 999; 2.x had 4 everywhere), plus
  `radii`, `space`, `control`, the type scale and a new `plot` block, all
  from the tokens. `typography$base_size` is `type.body` (14).

## ggplot2 (T8.2, T8.3)

* `theme_chanwe()` takes the Q3 look: horizontal gridlines only, 1px of
  `plot.grid` (ink-fg at 25%) on every surface; no axis lines and no ticks;
  axis text and titles, legend text and facet strips in JetBrains Mono at
  the compact size (`type.caption`, scaled with `base_text_size`, which is
  `type.body`) in `plot.axis-text`; title in `plot.title`; legend
  left-aligned with pill-shaped keys; facet strips mono regular (was mono
  Thin).
* New `theme_chanwe(grid = "y" | "x" | "none")`: `"x"` for horizontal bars.
* **Changed default:** the caption is a JetBrains Mono label at the compact
  size (v2 keeps orange for the focus series and never fills an area with
  it). `theme_chanwe(caption_style = "stamp")` brings back the 2.x orange
  stamp.
* New colour rule (C1): `scale_color_chanwe_focus()` /
  `scale_fill_chanwe_focus()` colour the focus series orange
  (`plot.focus`) and every other series on the slate ramp;
  `chanwe_focus_colors()` returns the same colours for any other engine. The
  categorical `scale_*_chanwe_d()` stays for charts with no focus series.
* New `geom_chanwe_col()` / `geom_chanwe_bar()`: bars with 3px
  (`plot.bar-radius`) rounded ends, square at the baseline; in a stack only
  the outer segment is rounded; horizontal and negative bars round the right
  way; non-linear coordinates fall back to square bars. Drawn with grid
  alone, so no new dependency (`ggchicklet` is not on CRAN and rounds the
  base too).
* New `draw_key_chanwe_pill()`: the pill legend key (default for the
  rounded bars; `key_glyph = draw_key_chanwe_pill` for any layer).

## Tables and HTML (T8.3, T8.4)

* `chanwe_kbl()` draws a v2 pane (brand-v2 Q1 B): a block with the 16px
  surface radius (scaled to the document like the type: 8pt at the default
  7pt body), a hairline border, column labels on the slate tint, hairline
  rows, totals on the tint, and the source line as a mono label. Colours,
  fonts and radii come from `chanwe_tokens`. New arguments `pane = TRUE`
  and `caption_style`; `top_border` now defaults to `NULL` (off in a pane)
  and `highlight_color` to `NULL` (the `surface-slate` token).
* `chanwe_gt()` is a pane (16px, hairline, overflow clipped) with the tint
  header, fg-muted mono column labels (were orange), 1px hairline rows, no
  vertical stub rule, a mono caption. New argument `caption_style`.
* `chanwe_reactable()`: header, table and caption form one pane (16px
  corners, hairline); tint header with fg-muted mono labels (were orange);
  tint row hover; pill page buttons (tint and orange text on hover, the
  current page an obsidian pill) and a pill search field; mono caption. New
  argument `caption_style`.
* `chanwe_highchart()`: `plot.grid` y grid at 1px, mono axis labels at the
  compact size in `plot.axis-text`, 3px rounded columns and bars, pill
  legend symbols, `plot.line-width` lines, a mono caption, and the
  categorical palette from the tokens. New arguments `focus` (the v2 colour
  rule by series name, focus drawn on top) and `caption_style`.
* `options(chanwer.caption_style = "stamp")` restores the orange stamp in
  every helper at once.

## Showcases and tests (T8.5)

* `chanwer-showcase-pdf.qmd` and `chanwer-showcase-html.qmd` open with a
  "CHANWE v2 in charts" section (focus palette, focus bars, focus lines),
  use the rounded bars and the focus rule throughout, and were re-rendered.
* vdiffr snapshot tests for the v2 look (`tests/testthat/test-snapshots.R`):
  focus bars, focus lines with pill keys, stacked horizontal bars, the
  stamp caption and the focus palette. `vdiffr` joins Suggests; `ggplot2`
  now needs 3.5.0 or later.

# chanwer 2.6.1

* `inst/assets/Logo_Color.png` and `Logo_Negro.png` are the wordmark alone
  (chanwe-brandbook `Marca_Color` and `Marca_Obsidiana`, 2400 × 493). They were
  the lockup with the tagline «estrategia para crecer», which the brand retired
  on 2026-10-08: the mark goes without it. Same names and colours, so
  `chanwe_logo_path("Logo_Color.png")` keeps working; the image is shorter
  (aspect 4.87:1, was 3.58:1), so a fixed height draws it wider.

# chanwer 2.6.0

chanwer now follows the CHANWE brand guidelines (chanwe-brandbook
`brand/tokens/tokens.json`, `brand/fonts` and the `sistema-de-marca` guide).
The defaults changed, so this is a minor release.

## Fonts

* The brand trio by role: **Satoshi** for text, **Schibsted Grotesk** for
  titles, **JetBrains Mono** for eyebrows, labels and metadata. Cormorant
  Garamond stays only for editorial italics and numerals (KPI hero value,
  subtitle notes). Inter is retired.
* `theme_chanwe()`: `base_family` defaults to `"Satoshi"` (was `"Inter"`),
  and the root `text` element now carries it (it was dropped by
  `%+replace%`, so unstyled text fell back to the device sans). Axis tick
  labels are JetBrains Mono, like the axis titles, legends and the highcharter
  axes.
* `chanwe_gt()`, `chanwe_reactable()`, `chanwe_highchart()`: Satoshi body
  text and subtitles (the font stacks follow `tokens.json`, without Inter).
* `chanwe_kbl()`: Satoshi subtitle and text cells (the guide sets tables in
  Satoshi); right-aligned figures stay in JetBrains Mono.
* `chanwe_preview_palette()`: swatch labels in JetBrains Mono, title in
  Schibsted Grotesk.
* `chanwe_brand_tokens()$typography$family` is `"Satoshi"`.
* The fonts ship with the package in `inst/fonts` (TTF for ggplot2 and
  Typst, WOFF2 in `inst/fonts/web` for HTML), copied from chanwe-brandbook.
  Nothing depends on the Quarto extension's font folder any more.
* `chanwe_load_fonts()` registers Satoshi (plus Light, Medium, SemiBold),
  Schibsted Grotesk (plus Medium, SemiBold), JetBrains Mono (plus Medium,
  Thin), Cormorant Garamond and Instrument Serif from those files. It now
  warns (class `chanwer_missing_font`) listing every missing file and the
  families affected, instead of skipping them silently, and leaves a family
  that is installed on the system under the same name to that copy.
* No Google Fonts. The HTML widgets' `chanwe-fonts` dependency and
  `chanwe_reporting_css()` load the bundled WOFF2 with local `@font-face`
  rules, so rendered reports make no font requests and work offline.

## Deprecations

* `theme_chanwe(base_family = "Inter")` (and `"Inter Light"`,
  `"Inter Medium"`) still works but warns and uses `"Satoshi"`
  (`"Satoshi Light"`, `"Satoshi Medium"`). No argument was renamed.
* `chanwe_load_fonts()` no longer registers the `"Inter"`, `"Inter Light"`
  and `"Inter Medium"` families.

## Colours

* `chanwe_palette("brand")` adds the `tokens.json` colours it was missing:
  `ink-light` `#232A35`, `surface-raised` `#FFFFFF`, `violet` `#7C3AED`,
  `violet-soft` `#EFE7FD`. The extension's `brand.yml` and `colors.json` gain
  `ink-light`, matching chanwe-brand.
* The legacy groups keep their names and lengths but are rebuilt from brand
  tokens; no retired or off-palette value is left (the old `#E94B2B` orange,
  the `#101010` black, `#F40C0C`, the warm greys):
  * `p13_orange` / `mb_orange`: tints of `primary` (was `#E94B2B`).
  * `p13_gray` / `mb_dark`: tints of `ink` (was `#101010`).
  * `p14_accents`: the red pair is `status-error` / `status-error-bg`; the
    magenta soft is a 75% tint of `chart-magenta`.
  * `p15_*`: coral from `primary`, vermillion from `chart-red`, mustard from
    `exec-status-regular`, violet from `violet` to `violet-soft`, teal from
    `chart-teal`, ink from `ink`; green, blue, yellow and cyan are rebuilt
    from their status/neon token and its soft partner (1-step rounding
    changes only).
* The sequential `"orange"`, `"mustard"` and `"ink"` ramps follow (the
  default continuous scale now runs to `primary` through its own tints).
* `chanwe_brand_tokens()$reporting$caption_color` is `fg-muted` `#475569`
  (was `fg-subtle` `#8A94A6`), and the reporting stylesheet's captions too:
  the guide keeps `fg-subtle` for large or decorative text.

## Rules

* One radius: `chanwe_brand_tokens()$geometry` is 4 for `radius_small`,
  `radius_base` and `radius_large` (were 3, 4, 6), and `chanwe_reactable()`
  page buttons take 4px corners (were square).
* `chanwe_highchart()` eyebrows are the brand eyebrow: an orange rule and
  uppercase JetBrains Mono with wide tracking (was a typed `——` prefix,
  without uppercase or tracking).

## Assets

* `inst/assets` marks are the current brandbook files: `Logo_Color.png`,
  `Logo_Negro.png` (lockups; the wordmark alone since the next release),
  `Logo_Color1.png`, `Logo_Blanco.png` (wordmarks), `Estrategia_Color1.png` (Aspa), `MH_Color.png` (Rombo) and
  `Tecno_Color.png` (Damero). The previous files were archive cuts in
  `#E94B2B` / `#101010`.
* `chanwe_logo_path()` no longer falls back to the repository's legacy
  top-level `assets/` folder.

# chanwer 2.5.0

* `brand.yml` palette, fonts, slate rules and orange stamp captions.
