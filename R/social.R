# chanwe_social_plot() / chanwe_social_table(): one chart or one table set
# for a phone, a screen or a page (Radar Task 311, decisions D145-D151). The
# frame is drawn with grid on a canvas measured in px at 72 dpi (1 pt = 1 px):
# an orange tab top-left, the header (eyebrow, title, subtitle), the body
# (a ggplot) and a footer (a hairline, an orange FUENTE pill with the source,
# an optional site on the right). Every colour is a token.
#
# Layout, bottom-up in canvas units (grid's y runs upwards):
#   foot       = bottom + m * 0.8 + src          the footer's text line
#   rule       = foot + src * 1.6                the hairline above it
#   body_bot   = rule + 28k (52k in style A)     the chart's lower edge
#   body_top   = H - top - head_h - 40k (84k with the C band)
# The header (tab, eyebrow, title, subtitle) stays within 25 % of the height
# (the story's reserved top zone not counted): the title shrinks, then the
# subtitle, until it fits.

# -- formats and styles ---------------------------------------------------------------------------------

.cws_formats <- list(
  portrait = list(w = 1080, h = 1350, unit = "px", type = "png", m = 72, top = 72, bottom = 0, safe_top = 0,
                  safe_bottom = 0, title = 58, sub = 32, axis = 28, label = 32, note = 34, src = 24,
                  months = 5, xbreaks = 5, max_bars = 24, k = 1),
  story = list(w = 1080, h = 1920, unit = "px", type = "png", m = 72, top = 170, bottom = 200, safe_top = 170,
               safe_bottom = 200, title = 66, sub = 34, axis = 30, label = 34, note = 36, src = 26,
               months = 4, xbreaks = 5, max_bars = 24, k = 1),
  square = list(w = 1080, h = 1080, unit = "px", type = "png", m = 64, top = 64, bottom = 0, safe_top = 0,
                safe_bottom = 0, title = 52, sub = 30, axis = 26, label = 30, note = 32, src = 22,
                months = 5, xbreaks = 5, max_bars = 24, k = 0.92),
  desktop = list(w = 1920, h = 1080, unit = "px", type = "png", m = 88, top = 60, bottom = 0, safe_top = 0,
                 safe_bottom = 0, title = 58, sub = 30, axis = 26, label = 30, note = 32, src = 22,
                 months = 8, xbreaks = 9, max_bars = 36, k = 0.95),
  print = list(w = 595.28, h = 841.89, unit = "pt", type = "pdf", m = 42, top = 40, bottom = 0, safe_top = 0,
               safe_bottom = 0, title = 22, sub = 12, axis = 9.5, label = 10.5, note = 11.5, src = 9,
               months = 6, xbreaks = 6, max_bars = 36, k = 0.4),
  print_landscape = list(w = 841.89, h = 595.28, unit = "pt", type = "pdf", m = 42, top = 32, bottom = 0,
                         safe_top = 0, safe_bottom = 0, title = 22, sub = 12, axis = 9.5, label = 10.5,
                         note = 11.5, src = 9, months = 10, xbreaks = 9, max_bars = 36, k = 0.4),
  # the chart alone, for a piece that carries its own title and source (chanwe-post's `graphic`, about 980 px
  # wide and 430-600 px tall under the big word): style "transparent" only; type a step above the phone
  # formats because the piece scales the image down to about 0.9
  graphic = list(w = 1080, h = 720, unit = "px", type = "png", m = 16, top = 16, bottom = 0, safe_top = 0,
                 safe_bottom = 0, title = 58, sub = 32, axis = 30, label = 34, note = 34, src = 24,
                 months = 5, xbreaks = 5, max_bars = 24, k = 1),
  graphic_wide = list(w = 1080, h = 540, unit = "px", type = "png", m = 16, top = 16, bottom = 0, safe_top = 0,
                      safe_bottom = 0, title = 58, sub = 32, axis = 30, label = 34, note = 34, src = 24,
                      months = 5, xbreaks = 5, max_bars = 24, k = 1)
)

# The formats that hold only the chart (style "transparent").
.cws_graphic_formats <- c("graphic", "graphic_wide")

# The tones of the transparent style, and the palette of `.cws_col()` each one reads.
.cws_tones <- c(dark = "obsidian", light = "light", orange = "orange")

# The transparent style's effects, in canvas units (1 unit = 1 px at scale 1) unless said.
.cws_fx <- list(
  shadow_drop = 4,                 # how far under its series the shadow sits
  shadow_spread = c(1.5, 14),      # the narrowest and the widest layer, past the series' own width
  shadow_layers = 8L,
  shadow_alpha = 0.028,            # each layer; eight of them reach about 20 % under the series
  area_alpha = 0.35,               # the area's colour at the top of its fade
  area_rows = 3,                   # raster rows per unit: one per device pixel at the default scale of 3
  area_cols = 1.5,                 # raster columns per unit: one per two device pixels at that scale
  noise = c(12.9898, 43758.5453),  # the fixed pseudo-random field of the dither
  end_label_max = 0.6,             # the widest end label, as a share of the chart's width
  end_label_whole = 10             # end labels show no decimals from this value up
)

.cws_styles <- function() {
  white <- .cw_tk("pure-white")
  ink <- .cw_tk("ink")
  orange <- chanwe_tokens$plot$focus
  list(
    A = list(key = "A", bg = .cw_tk("surface-sunken"), card = white, card_line = .cw_tk("rule"), band = NA,
             title = ink, sub = .cw_tk("body-fg"), eyebrow_col = .cw_tk("body-fg"), eyebrow = TRUE,
             texture = "none"),
    C = list(key = "C", bg = white, card = NA, card_line = NA, band = ink,
             title = white, sub = .cw_tk("rule-cool"), eyebrow_col = .cw_tk("rule-cool"), eyebrow = TRUE,
             texture = "none"),
    D = list(key = "D", bg = white, card = NA, card_line = NA, band = NA,
             title = ink, sub = .cw_tk("body-fg"), eyebrow_col = .cw_tk("body-fg"), eyebrow = FALSE,
             texture = "none"),
    # full bleed on the obsidian band (brand-v2, Surfaces): ink with the dot
    # field fading from the top-right corner and the top sheen
    obsidian = list(key = "obsidian", bg = ink, card = NA, card_line = NA, band = NA,
                    title = white, sub = .cw_tkd("fg-muted"), eyebrow_col = .cw_tkd("fg-subtle"), eyebrow = TRUE,
                    texture = "band"),
    # «naranja a sangre» (Radar D152, Ale 2026-12-09): the brand orange from edge to edge and
    # everything in white, as the report's primary inset; white on orange is the decided 3.65:1
    # exception (a darker orange reads as another orange); a very light white gloss from the top right
    orange = list(key = "orange", bg = orange, card = NA, card_line = NA,
                  band = NA, title = white, sub = .cw_alpha(white, 0.9), eyebrow_col = .cw_alpha(white, 0.85),
                  eyebrow = TRUE, texture = "gloss"),
    # the chart alone on a clear ground (Ale, 2026-12-12), for a social piece that carries the ground, the
    # title and the source: no card, band, tab, header or footer; the colours come from the `tone`
    transparent = list(key = "transparent", bg = "transparent", card = NA, card_line = NA, band = NA,
                       title = NA, sub = NA, eyebrow_col = NA, eyebrow = FALSE, texture = "none")
  )
}

# A colour of the dark theme by name.
.cw_tkd <- function(name) {
  value <- chanwe_tokens$colors_dark[[name]]
  if (is.null(value)) stop(sprintf("`%s` is not a dark colour in chanwe_tokens.", name), call. = FALSE)
  value
}

# The body's colours, by role, for each style.
.cws_col <- function(style = "C") {
  sl <- chanwe_tokens$plot$slate
  ink <- .cw_tk("ink"); white <- .cw_tk("pure-white"); orange <- chanwe_tokens$plot$focus
  light <- list(
    focus = orange, others = sl[c(3, 4, 2, 5)], other_label = sl[[2]],
    bar_single = sl[[3]], bar_others = sl[c(2, 4)], bar_text = sl[c(2, 3)],
    grid = .cw_tk("rule-cool"), base = sl[[3]], axis = .cw_tk("body-fg"), note = .cw_tk("body-fg"), leader = ink,
    pill_bg = ink, pill_fg = white, halo = orange, tile = .cw_tk("surface-slate"), tile_fg = ink, hi = ink,
    hi_fg = white, row_label = ink, col_label = .cw_tk("body-fg"), hair = .cw_tk("border-cool"),
    src_pill = orange, src_pill_fg = white, src = .cw_tk("body-fg"), site = .cw_tk("body-fg"), tab = orange,
    key_label = ink,
    # signed bars: the brand's sign colours (chanwer's signed-positive / signed-negative)
    pos = .cw_tk("kpi-green"), neg = .cw_tk("kpi-red")
  )
  switch(style,
    obsidian = utils::modifyList(light, list(
      # light slates of the dark theme: 6.8-12.6:1 on ink
      others = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700"), .cw_tkd("fg-subtle"), .cw_tkd("body-fg")),
      other_label = .cw_tkd("body-fg"),
      bar_single = .cw_tkd("fg-subtle"), bar_others = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700")),
      bar_text = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700")),
      grid = .cw_tkd("rule-cool"), base = .cw_tkd("fg-subtle"), axis = .cw_tkd("fg-muted"), note = .cw_tkd("fg-muted"),
      leader = .cw_tkd("fg-muted"), pill_bg = white, pill_fg = ink, tile = .cw_tkd("canvas"), tile_fg = white,
      hi = white, hi_fg = ink, row_label = white, col_label = .cw_tkd("fg-muted"), hair = .cw_tkd("border-cool"),
      src = .cw_tkd("fg-muted"), site = .cw_tkd("fg-muted"), key_label = white,
      # the dark theme's sign colours: kpi-green and kpi-red are too dark on ink
      pos = .cw_tkd("signal-ok"), neg = .cw_tkd("signal-fail")
    )),
    # on the brand orange: every text, the focus and the pills white; the other series in ink
    orange = utils::modifyList(light, list(
      focus = white, others = c(ink, .cw_alpha(ink, 0.6), .cw_alpha(white, 0.55), .cw_alpha(ink, 0.35)),
      other_label = ink, bar_single = white, bar_others = c(ink, .cw_alpha(ink, 0.5)),
      bar_text = c(white, white), grid = .cw_alpha(white, 0.22), base = .cw_alpha(white, 0.75), axis = white,
      note = white, leader = white, pill_bg = white, pill_fg = ink, halo = white, tile = .cw_alpha(ink, 0.18),
      tile_fg = white, hi = white, hi_fg = ink, row_label = white, col_label = .cw_alpha(white, 0.85),
      hair = .cw_alpha(white, 0.25), src_pill = white, src_pill_fg = ink, src = white, site = white, tab = white,
      key_label = white,
      # green and red do not read on orange: white up, ink down
      pos = white, neg = ink
    )),
    light
  )
}

# The obsidian band's texture (brand-v2, Surfaces): the top sheen, white
# fading from 5 % to nothing over the top third, and the dot field, one dot
# of `dots.size` every `dots.step` CSS px, drawn at twice that in image px
# (a 1080 px image is seen about 390 CSS px wide on a phone, so 1 px would
# vanish) and scaled with the format, white at 5 % (`dots.on-ink`) in the
# top-right corner, gone 70 % of the way across (`dots.fade-reach`).
.cws_band_texture <- function(W, H, k) {
  white <- .cw_tk("pure-white")
  # the sheen as one raster column, so it fades without seams
  ramp <- .cw_alpha(white, 0.05 * (1 - seq(0, 1, length.out = 64)))
  sheen <- list(grid::rasterGrob(matrix(ramp, ncol = 1), x = 0, y = H, width = W, height = H / 3,
                                 just = c(0, 1), default.units = "native", interpolate = TRUE))
  step <- chanwe_tokens$dots$step * 2 * k
  size <- chanwe_tokens$dots$size * 2 * k
  xs <- seq(step / 2, W, by = step); ys <- seq(H - step / 2, 0, by = -step)
  grid_xy <- expand.grid(x = xs, y = ys)
  reach <- 0.7 * sqrt(W^2 + H^2)
  dist <- sqrt((W - grid_xy$x)^2 + (H - grid_xy$y)^2)
  a <- 0.05 * pmax(0, 1 - dist / reach)
  keep <- a > 0.004
  dots <- grid::circleGrob(grid_xy$x[keep], grid_xy$y[keep], r = size / 2, default.units = "native",
                           gp = grid::gpar(fill = .cw_alpha(white, round(a[keep] * 255) / 255), col = NA))
  grid::gTree(children = do.call(grid::gList, c(sheen, list(dots))), name = "chanwe_social_band")
}

# The orange's gloss (Ale 2026-12-09: «a slight effect of white gloss, very light»): one soft white
# light from the brand's texture origin, the top-right corner (`dots.origin`), at most 10 % white,
# easing out by three quarters of the diagonal; one raster, so it fades without seams. The title sits
# on the left, clear of its brightest part.
.cws_gloss_texture <- function(W, H, k) {
  white <- .cw_tk("pure-white")
  nx <- 96L; ny <- max(2L, round(nx * H / W))
  # a raster's first row is drawn at the top: `down` is each row's distance from the top edge
  gx <- (seq_len(nx) - 0.5) / nx * W; down <- (seq_len(ny) - 0.5) / ny * H
  d <- sqrt(outer(down^2, (W - gx)^2, `+`))
  a <- 0.10 * pmax(0, 1 - d / (0.75 * sqrt(W^2 + H^2)))^2
  m <- matrix(.cw_alpha(white, round(a * 255) / 255), nrow = ny)
  grid::gTree(children = grid::gList(grid::rasterGrob(m, x = 0, y = H, width = W, height = H, just = c(0, 1),
                                                      default.units = "native", interpolate = TRUE)),
              name = "chanwe_social_gloss")
}

.cws_title_family <- function() {
  reg <- if (requireNamespace("systemfonts", quietly = TRUE)) systemfonts::registry_fonts()$family else character(0)
  if ("Schibsted Grotesk SemiBold" %in% reg) "Schibsted Grotesk SemiBold" else "Schibsted Grotesk"
}

#' Formats for Social and Print Templates
#'
#' The canvases [chanwe_social_plot()] and [chanwe_social_table()] draw on: `portrait` (1080 x 1350 px, the
#' default), `story` (1080 x 1920 px, with the top 170 px and the bottom 200 px kept clear for Instagram's
#' controls), `square` (1080 x 1080 px), `desktop` (1920 x 1080 px, 16:9), the A4 pages `print` and
#' `print_landscape` (in pt, saved as vector PDF), and two boxes for the chart alone, for `style = "transparent"`
#' only: `graphic` (1080 x 720 px, 3:2) and `graphic_wide` (1080 x 540 px, 2:1), sized for the `graphic` of a
#' chanwe-post piece (about 980 px wide under its big word).
#'
#' @return A data frame with one row per format: `format`, `width`, `height`, `unit` (`"px"` or `"pt"`), `file`
#'   (`"png"` or `"pdf"`), `safe_top` and `safe_bottom` (the reserved zones, in the format's unit).
#' @export
#' @examples
#' chanwe_social_formats()
chanwe_social_formats <- function() {
  f <- .cws_formats
  data.frame(
    format = names(f),
    width = vapply(f, `[[`, numeric(1), "w"),
    height = vapply(f, `[[`, numeric(1), "h"),
    unit = vapply(f, `[[`, character(1), "unit"),
    file = vapply(f, `[[`, character(1), "type"),
    safe_top = vapply(f, `[[`, numeric(1), "safe_top"),
    safe_bottom = vapply(f, `[[`, numeric(1), "safe_bottom"),
    row.names = NULL, stringsAsFactors = FALSE
  )
}

# -- validation -----------------------------------------------------------------------------------------

.cws_check_text <- function(x, name, fn, empty_ok = FALSE, null_ok = FALSE) {
  if (is.null(x) && null_ok) return(invisible(NULL))
  if (!is.character(x) || length(x) != 1L || is.na(x) || (!empty_ok && !nzchar(trimws(x)))) {
    stop(sprintf("%s(): `%s` must be a single, non-empty string.", fn, name), call. = FALSE)
  }
  invisible(x)
}

.cws_check <- function(data, title, subtitle, source, unit, format, style, site, eyebrow, fn, tone = "dark") {
  if (!is.data.frame(data)) stop(sprintf("%s(): `data` must be a data frame.", fn), call. = FALSE)
  miss <- setdiff(c("date", "series", "value"), names(data))
  if (length(miss)) {
    stop(sprintf("%s(): `data` needs the columns date, series and value; missing: %s.", fn,
                 paste(miss, collapse = ", ")), call. = FALSE)
  }
  if (!nrow(data)) stop(sprintf("%s(): `data` has no rows.", fn), call. = FALSE)
  if (!inherits(data$date, "Date")) {
    stop(sprintf("%s(): `data$date` must be a Date (use as.Date()).", fn), call. = FALSE)
  }
  if (!is.numeric(data$value)) stop(sprintf("%s(): `data$value` must be numeric.", fn), call. = FALSE)
  if (!any(is.finite(data$value) & !is.na(data$date))) {
    stop(sprintf("%s(): `data` has no finite value with a date.", fn), call. = FALSE)
  }
  if (anyNA(data$series)) stop(sprintf("%s(): `data$series` has missing labels.", fn), call. = FALSE)
  styles <- c("A", "C", "D", "obsidian", "orange", "transparent")
  if (!is.character(style) || length(style) != 1L || !style %in% styles) {
    stop(sprintf(paste0("%s(): unknown `style` \"%s\"; use \"C\" (the default), \"A\", \"D\", \"obsidian\", ",
                        "\"orange\" or \"transparent\"."), fn, paste(style, collapse = ", ")), call. = FALSE)
  }
  # the transparent chart draws no header or footer: the piece around it carries them
  bare <- style == "transparent"
  # the tone is the transparent style's alone: the other styles ignore it
  if (bare && (!is.character(tone) || length(tone) != 1L || !tone %in% names(.cws_tones))) {
    stop(sprintf("%s(): unknown `tone` \"%s\"; use \"dark\" (the default), \"light\" or \"orange\".", fn,
                 paste(tone, collapse = ", ")), call. = FALSE)
  }
  .cws_check_text(title, "title", fn, null_ok = bare)
  .cws_check_text(subtitle, "subtitle", fn, null_ok = bare)
  .cws_check_text(source, "source", fn, null_ok = bare)
  .cws_check_text(unit, "unit", fn, empty_ok = TRUE)
  .cws_check_text(site, "site", fn, null_ok = TRUE)
  .cws_check_text(eyebrow, "eyebrow", fn, null_ok = TRUE)
  if (!is.character(format) || length(format) != 1L || !format %in% names(.cws_formats)) {
    stop(sprintf("%s(): unknown `format` \"%s\"; use one of %s.", fn, paste(format, collapse = ", "),
                 paste(names(.cws_formats), collapse = ", ")), call. = FALSE)
  }
  if (format %in% .cws_graphic_formats && !bare) {
    stop(sprintf("%s(): the format `%s` takes only style = \"transparent\" (the chart alone).", fn, format),
         call. = FALSE)
  }
  if (bare && .cws_formats[[format]]$type != "png") {
    stop(sprintf(paste0("%s(): the transparent style draws a PNG; use a screen format (%s), not `%s`."), fn,
                 paste(names(.cws_formats)[vapply(.cws_formats, `[[`, character(1), "type") == "png"],
                       collapse = ", "), format), call. = FALSE)
  }
  chanwe_require_package("ragg")
  chanwe_require_package("systemfonts")
  chanwe_load_fonts()
  d <- data.frame(date = data$date, series = as.character(data$series), value = data$value,
                  stringsAsFactors = FALSE)
  d[!is.na(d$date), , drop = FALSE]
}

# -- text helpers ---------------------------------------------------------------------------------------

# Satoshi has no no-break space and no ordinal indicator: Typst's SVG text (the
# PDF route) would set the whole line in another font, so a page writes a space
# and a degree sign. On PNG ragg falls back glyph by glyph and keeps them.
.cws_txt <- function(x, f) {
  if (is.null(x) || f$type != "pdf") return(x)
  gsub("\u00a0", " ", gsub("\u00ba", "\u00b0", x, fixed = TRUE), fixed = TRUE)
}

# A no-break space before "%" so the number and its unit never part.
.cws_nbsp <- function(x) gsub(" %", "\u00a0%", x, fixed = TRUE)

.cws_tw <- function(s, fam, size, weight = "normal", italic = FALSE) {
  if (!length(s)) return(0)
  as.numeric(systemfonts::string_width(s, family = fam, size = size, res = 72, weight = weight, italic = italic))
}

# Greedy wrap on spaces (a no-break space never breaks); two lines are
# balanced: the split whose longer line is shortest.
.cws_wrap <- function(text, fam, size, width) {
  words <- strsplit(text, " ", fixed = TRUE)[[1]]
  words <- words[nzchar(words)]
  if (!length(words)) return("")
  lines <- character(0); cur <- ""
  for (w in words) {
    cand <- if (nzchar(cur)) paste(cur, w) else w
    if (nzchar(cur) && .cws_tw(cand, fam, size) > width) { lines <- c(lines, cur); cur <- w } else cur <- cand
  }
  lines <- c(lines, cur)
  if (length(lines) == 2L && length(words) > 1L) {
    best <- NULL; bw <- Inf
    for (i in seq_len(length(words) - 1L)) {
      a <- paste(words[1:i], collapse = " "); b <- paste(words[-(1:i)], collapse = " ")
      m <- max(.cws_tw(a, fam, size), .cws_tw(b, fam, size))
      if (m <= width && m < bw) { bw <- m; best <- c(a, b) }
    }
    if (!is.null(best)) lines <- best
  }
  lines
}

# The header that fits: the title in one or two lines and the header within
# 25 % of the height; the title shrinks first (to 76 %), then the subtitle (to
# 85 %).
.cws_fit_header <- function(title, subtitle, eyebrow, f, s, inner, tf) {
  eh <- if (s$eyebrow && !is.null(eyebrow)) f$src * 1.9 else 0
  measure <- function(ts, ss) {
    ttl <- .cws_wrap(title, tf, f$title * ts, inner)
    sub <- .cws_wrap(subtitle, "Satoshi", f$sub * ss, inner)
    h <- eh + length(ttl) * f$title * ts * 1.08 + 14 * f$k + length(sub) * f$sub * ss * 1.3
    list(ttl = ttl, sub = sub, title = f$title * ts, sub_size = f$sub * ss, eh = eh, h = h,
         frac = (f$top - f$safe_top + h) / f$h)
  }
  for (ss in c(1, 0.92, 0.85)) for (ts in seq(1, 0.76, by = -0.04)) {
    r <- measure(ts, ss)
    if (length(r$ttl) <= 2L && length(r$sub) <= 2L && r$frac <= 0.25) return(r)
  }
  r <- measure(0.76, 0.85)
  warning(sprintf(paste0("The header does not fit: the title takes %d lines and the subtitle %d (the most is 2 ",
                         "each) and the header %.0f %% of the height (the most is 25 %%). Shorten them."),
                  length(r$ttl), length(r$sub), 100 * r$frac), call. = FALSE)
  r
}

# -- the frame ------------------------------------------------------------------------------------------

# The bars' pill legend: a key and a bold name per series, from `x` rightwards on the line `ly` (canvas units).
.cws_legend_grobs <- function(legend, x, ly, f, col) {
  nat <- function(v) grid::unit(v, "native")
  g <- list()
  for (i in seq_along(legend$labels)) {
    g[[paste0("key", i)]] <- grid::roundrectGrob(nat(x), nat(ly), nat(f$axis * 1.3), nat(f$axis * 0.55),
                                                 just = c(0, 0.5), r = grid::unit(f$axis * 0.275, "pt"),
                                                 gp = grid::gpar(fill = legend$cols[[i]], col = NA))
    lab <- .cws_txt(legend$labels[[i]], f)
    g[[paste0("key_label", i)]] <- grid::textGrob(lab, x + f$axis * 1.7, ly, just = c(0, 0.5),
                                                  default.units = "native",
                                                  gp = grid::gpar(fontfamily = "Satoshi", fontface = "bold",
                                                                  fontsize = f$axis, col = col$key_label))
    x <- x + f$axis * 1.7 + .cws_tw(lab, "Satoshi", f$axis, "bold") + f$axis * 1.4
  }
  g
}

.cws_frame <- function(f, s, title, subtitle, source, eyebrow, site, legend = NULL) {
  if (identical(s$key, "transparent")) return(.cws_frame_bare(f, s, legend))
  W <- f$w; H <- f$h; M <- f$m; k <- f$k; inner <- W - 2 * M
  tf <- .cws_title_family()
  col <- .cws_col(s$key)
  col$ground <- if (!is.na(s$card)) s$card else s$bg
  hd <- .cws_fit_header(title, subtitle, eyebrow, f, s, inner, tf)
  band <- !is.na(s$band)
  foot <- f$bottom + M * 0.8 + f$src
  rule <- foot + f$src * 1.6
  body_bot <- rule + (if (!is.na(s$card)) 52 else 28) * k
  body_top <- H - f$top - hd$h - (if (band) 84 else 40) * k
  nat <- function(v) grid::unit(v, "native")
  g <- list()
  if (!is.null(legend)) {
    # a pill legend under the header, used only when the bars' names cannot sit beside them
    g <- .cws_legend_grobs(legend, M, body_top - f$axis * 0.2, f, col)
    body_top <- body_top - f$axis * 1.8
  }
  head_bottom <- f$top + hd$h + (if (band) 44 * k else 0)
  g$bg <- grid::rectGrob(0, 0, W, H, just = c(0, 0), default.units = "native",
                         gp = grid::gpar(fill = s$bg, col = NA))
  if (identical(s$texture, "band")) g$texture <- .cws_band_texture(W, H, k)
  if (identical(s$texture, "gloss")) g$texture <- .cws_gloss_texture(W, H, k)
  if (band) {
    g$band <- grid::rectGrob(0, H, W, head_bottom, just = c(0, 1), default.units = "native",
                             gp = grid::gpar(fill = s$band, col = NA))
  }
  if (!is.na(s$card)) {
    g$card <- grid::roundrectGrob(nat(M - 24 * k), nat(body_bot - 24 * k), nat(inner + 48 * k),
                                  nat(body_top - body_bot + 48 * k), just = c(0, 0), r = grid::unit(16 * k, "pt"),
                                  gp = grid::gpar(fill = s$card, col = s$card_line, lwd = 1.5 * k))
  }
  g$tab <- grid::rectGrob(M, H, 84 * k, 12 * k, just = c(0, 1), default.units = "native",
                          gp = grid::gpar(fill = col$tab, col = NA))
  y <- H - f$top
  if (s$eyebrow && !is.null(eyebrow)) {
    g$eyebrow <- grid::textGrob(.cws_txt(toupper(eyebrow), f), M, y, just = c(0, 1), default.units = "native",
                                gp = grid::gpar(fontfamily = "JetBrains Mono", fontsize = f$src, col = s$eyebrow_col))
  }
  y <- y - hd$eh
  for (i in seq_along(hd$ttl)) {
    g[[paste0("title", i)]] <- grid::textGrob(.cws_txt(hd$ttl[[i]], f), M, y, just = c(0, 1), default.units = "native",
                                              gp = grid::gpar(fontfamily = tf, fontsize = hd$title, col = s$title))
    y <- y - hd$title * 1.08
  }
  y <- y - 14 * k
  for (i in seq_along(hd$sub)) {
    g[[paste0("subtitle", i)]] <- grid::textGrob(.cws_txt(hd$sub[[i]], f), M, y, just = c(0, 1),
                                                 default.units = "native",
                                                 gp = grid::gpar(fontfamily = "Satoshi", fontsize = hd$sub_size,
                                                                 col = s$sub))
    y <- y - hd$sub_size * 1.3
  }
  # the footer: a hairline across, the source after an orange pill, the site on the right
  g$rule <- grid::segmentsGrob(M, rule, W - M, rule, default.units = "native",
                               gp = grid::gpar(col = col$hair, lwd = 1.5 * k))
  pill <- "FUENTE"; ps <- f$src * 0.85
  pw <- .cws_tw(pill, "JetBrains Mono", ps) + f$src * 1.2
  g$pill <- grid::roundrectGrob(nat(M), nat(foot), nat(pw), nat(f$src * 1.55), just = c(0, 0.5),
                                r = grid::unit(f$src * 0.78, "pt"), gp = grid::gpar(fill = col$src_pill, col = NA))
  g$pill_text <- grid::textGrob(pill, M + pw / 2, foot, just = c(0.5, 0.5), default.units = "native",
                                gp = grid::gpar(fontfamily = "JetBrains Mono", fontsize = ps, col = col$src_pill_fg))
  site_w <- 0
  if (!is.null(site)) {
    site_w <- .cws_tw(site, "JetBrains Mono", f$src) + f$src
    g$site <- grid::textGrob(.cws_txt(site, f), W - M, foot, just = c(1, 0.5), default.units = "native",
                             gp = grid::gpar(fontfamily = "JetBrains Mono", fontsize = f$src, col = col$site))
  }
  room <- inner - pw - f$src * 0.6 - site_w
  src_size <- f$src
  src <- source
  while (.cws_tw(src, "Satoshi", src_size) > room && src_size > f$src * 0.82) src_size <- src_size * 0.96
  if (.cws_tw(src, "Satoshi", src_size) > room) {
    while (nchar(src) > 1 && .cws_tw(paste0(src, "\u2026"), "Satoshi", src_size) > room) src <- substr(src, 1, nchar(src) - 1)
    src <- paste0(trimws(src), "\u2026")
  }
  g$source <- grid::textGrob(.cws_txt(src, f), M + pw + f$src * 0.6, foot, just = c(0, 0.5), default.units = "native",
                             gp = grid::gpar(fontfamily = "Satoshi", fontsize = src_size, col = col$src))
  usable <- H - f$safe_top - f$safe_bottom
  list(grobs = g, col = col, body = c(x = M, y = body_bot, w = inner, h = body_top - body_bot),
       layout = list(header = hd$frac,
                     body = (H - head_bottom - rule) / usable,
                     title_lines = length(hd$ttl), title_size = hd$title, subtitle_size = hd$sub_size))
}

# The transparent style's frame (Ale, 2026-12-12): nothing drawn, only the body's box (the canvas inside the
# margins and the story's reserved zones) and the tone's colours. `ground` is NA: no knockout under the y
# labels and no halo under the focus line, since the ground behind the image is unknown (a slate, obsidian,
# dusk, orange or a photo). `area` asks the line body for the gradient under the focus line.
.cws_frame_bare <- function(f, s, legend = NULL) {
  W <- f$w; H <- f$h; M <- f$m; k <- f$k
  col <- .cws_col(.cws_tones[[s$tone]])
  col$ground <- NA
  # the x axis at full contrast, its line, ticks and labels in one ink per tone (Ale, 2026-12-12), so it reads on a
  # photograph too: white on dark and on orange, fg-muted on light
  col$axis <- col$base <- switch(s$tone, light = .cw_tk("fg-muted"), .cw_tk("pure-white"))
  # on orange the single series' bars are white like its last one: the others step back to white at 55 %
  if (identical(s$tone, "orange")) col$bar_single <- .cw_alpha(.cw_tk("pure-white"), 0.55)
  # on dark the second series is white at 85 %: the dark theme's slate fades out on a photograph
  if (identical(s$tone, "dark")) col$others[1] <- .cw_alpha(.cw_tk("pure-white"), 0.85)
  # a soft shadow under the series lifts them off the ground (Ale, 2026-12-12): black on dark, ink elsewhere
  col$shadow <- if (identical(s$tone, "dark")) .cw_tk("pure-black") else .cw_tk("ink")
  body_bot <- f$bottom + M * 0.5
  body_top <- H - f$top
  g <- list()
  if (!is.null(legend)) {
    # the bars' pill legend, at the top of the box
    g <- .cws_legend_grobs(legend, M, body_top - f$axis * 0.4, f, col)
    body_top <- body_top - f$axis * 1.4
  }
  usable <- H - f$safe_top - f$safe_bottom
  list(grobs = g, col = col, area = TRUE, xonly = TRUE, shadow = TRUE,
       body = c(x = M, y = body_bot, w = W - 2 * M, h = body_top - body_bot),
       layout = list(header = 0, body = (body_top - body_bot) / usable, title_lines = 0L, title_size = 0,
                     subtitle_size = 0))
}

# The gradient under the focus line (the transparent style): the line's colour from 35 % at the top of the
# area to nothing at the baseline, one raster in canvas units, drawn over the gridlines and under the lines.
.cws_area_grob <- function(pn, colour, x, y, yb) {
  ok <- is.finite(x) & is.finite(y)
  x <- x[ok]; y <- y[ok]
  if (length(x) < 2L) return(NULL)
  # the fade as a dithered raster, not a linear gradient: 35 % of alpha over a tall area is fewer than 90 levels,
  # which an 8-bit gradient draws as visible bands; a dither of under one level per pixel hides the steps. The
  # raster covers the area's box and is clear above the line (its edge hides under the line), so it needs no
  # clipping path. Rows at 3 per unit and columns at 1.5: at the transparent PNG's scale of 3 a cell is one device
  # pixel tall and two wide, so the raster is drawn cell for pixel down the fade, with none doubled or dropped.
  x0 <- pn$x + min(x); w <- diff(range(x)); y0 <- pn$y + yb; h <- max(y) - yb
  if (w <= 0 || h <= 0) return(NULL)
  nr <- max(2L, ceiling(h * .cws_fx$area_rows)); nc <- max(2L, ceiling(w * .cws_fx$area_cols))
  cx <- min(x) + (seq_len(nc) - 0.5) / nc * w
  # the line's height over each column, along its path: a step repeats a date (the old value, then the new), and
  # the segment that starts at the last of those rows is the flat one
  idx <- findInterval(cx, x, rightmost.closed = TRUE, all.inside = TRUE)
  dx <- x[idx + 1L] - x[idx]
  top <- ifelse(dx > 0, y[idx] + (y[idx + 1L] - y[idx]) * (cx - x[idx]) / ifelse(dx > 0, dx, 1),
                pmax(y[idx], y[idx + 1L]))
  ry <- yb + h - (seq_len(nr) - 0.5) / nr * h                        # row centres, the first at the top
  a <- .cws_fx$area_alpha * 255 * (ry - yb) / h
  i <- seq_len(nr * nc)
  noise <- (sin(i * .cws_fx$noise[[1]]) * .cws_fx$noise[[2]]) %% 1    # a fixed pseudo-random field: the same image each run
  alpha <- pmin(255, floor(rep(a, times = nc) + noise)) * as.vector(outer(ry, top, "<="))
  rgb <- grDevices::col2rgb(colour)
  # one colour string per alpha level, looked up: the same matrix as a call per cell, far quicker on a tall area
  levels <- grDevices::rgb(rgb[1], rgb[2], rgb[3], 0:255, maxColorValue = 255)
  m <- matrix(levels[alpha + 1L], nrow = nr, ncol = nc)
  grid::rasterGrob(m, x = x0, y = y0, width = w, height = h, just = c(0, 0), default.units = "native",
                   interpolate = FALSE, name = "chanwe_social_area")
}

# Assemble the frame and the body into one gTree on a canvas of W x H native
# units. The ggplot is turned into a gtable on a throwaway ragg device of the
# canvas' size, so no Rplots.pdf is opened.
.cws_build <- function(kind, f, s, fr, body, format, style) {
  W <- f$w; H <- f$h
  tmp <- tempfile(fileext = ".png")
  ragg::agg_png(tmp, width = ceiling(W), height = ceiling(H), res = 72, units = "px")
  dev <- grDevices::dev.cur()
  on.exit({ grDevices::dev.off(dev); unlink(tmp) }, add = TRUE)
  axes <- !inherits(body, "ggplot")
  plot <- if (axes) body$plot else body
  # a series of one point draws no line, and ggplot2 says so each time: the dot and the pill carry it
  gt <- suppressMessages(ggplot2::ggplotGrob(plot))
  b <- if (axes) c(x = body$panel$x, y = body$panel$y, w = body$panel$w, h = body$panel$h) else fr$body
  gt$vp <- grid::viewport(x = grid::unit(b[["x"]], "native"), y = grid::unit(b[["y"]], "native"),
                          width = grid::unit(b[["w"]], "native"), height = grid::unit(b[["h"]], "native"),
                          just = c(0, 0), name = "chanwe_social_body")
  g <- fr$grobs
  ground <- c("bg", "texture", "band", "card")
  kids <- c(g[intersect(ground, names(g))], if (axes) body$under, list(body = gt), if (axes) body$over,
            g[setdiff(names(g), ground)])
  tree <- grid::gTree(children = do.call(grid::gList, unname(kids)), name = "chanwe_social",
                      vp = grid::viewport(xscale = c(0, W), yscale = c(0, H), name = "chanwe_social_canvas"))
  x <- structure(list(grob = tree, plot = plot, width = W, height = H, unit = f$unit, file = f$type,
                      format = format, style = style, kind = kind, background = s$bg, layout = fr$layout,
                      frame = names(fr$grobs)[!grepl("^key", names(fr$grobs))], colours = fr$col,
                      tone = s$tone),
                 class = "chanwe_social")
  if (axes) x$axes <- list(y = body$ylabels, x = body$xlabels, breaks = body$ybreaks)
  # how far the last-value pill sits from the lines (canvas px; 0 means it touches one): line charts only
  if (!is.null(body$pill_clear)) x$pill_clear <- body$pill_clear
  x
}

#' @export
print.chanwe_social <- function(x, ...) {
  grid::grid.newpage()
  grid::grid.draw(x$grob)
  invisible(x)
}

#' @export
format.chanwe_social <- function(x, ...) {
  sprintf("<chanwe_social %s: %s, style %s%s, %s x %s %s>", x$kind, x$format, x$style,
          if (identical(x$style, "transparent")) paste0(" (", x$tone, ")") else "",
          format(x$width), format(x$height), x$unit)
}

# -- numbers --------------------------------------------------------------------------------------------

.cws_suffix <- function(unit) if (nzchar(unit)) paste0("\u00a0", unit) else ""

.cws_digits <- function(v) {
  v <- v[is.finite(v)]
  d <- 0L
  while (d < 3L && any(abs(v * 10^d - round(v * 10^d)) > 1e-6)) d <- d + 1L
  d
}

.cws_value <- function(v, unit = "") {
  chanwe_format_number(v, digits = if (max(abs(v), na.rm = TRUE) >= 1000) 0 else 1, suffix = .cws_suffix(unit))
}

# A real minus sign (U+2212, which Satoshi has) for negative figures.
.cws_minus <- function(x) sub("^-", "\u2212", x)

# -- axes -----------------------------------------------------------------------------------------------
#
# The axes follow the Economist / FT / Datawrapper conventions (Ale,
# 2026-12-09): the plot runs the full width between the margins; each y label
# sits on top of its gridline at the left edge, on a knockout of the ground so
# a line passing under it never blurs it, the unit only on the top one; 4 or 5
# gridlines, the top one just above the data; gridlines and the baseline
# snapped to whole pixels; short ticks under the baseline with the x labels
# centred on them, the first and the last kept inside the plot.

# 4 or 5 gridlines on a nice step (1, 2, 2.5 or 5 x 10^n) wasting the least room.
.cws_ybreaks <- function(lo, hi, bars = FALSE) {
  if (bars) { lo <- min(lo, 0); hi <- max(hi, 0) } else {
    if (lo > 0 && lo <= 0.25 * hi) lo <- 0
    if (hi < 0 && hi >= 0.25 * lo) hi <- 0
  }
  if (hi == lo) { hi <- hi + max(1, abs(hi) * 0.1); lo <- lo - if (lo == 0) 0 else max(1, abs(lo) * 0.1) }
  span <- hi - lo
  best <- NULL; bw <- Inf
  for (e in (floor(log10(span)) - 2):(floor(log10(span)) + 1)) for (m in c(1, 2, 2.5, 5)) {
    st <- m * 10^e
    b0 <- floor(lo / st + 1e-9) * st; b1 <- ceiling(hi / st - 1e-9) * st
    n <- round((b1 - b0) / st) + 1
    if (n < 4 || n > 5) next
    waste <- ((b1 - hi) + (lo - b0)) / span + (if (n == 5) 0 else 0.01)
    if (waste < bw) { bw <- waste; best <- seq(b0, b1, by = st) }
  }
  if (is.null(best)) best <- pretty(c(lo, hi), n = 4)
  round(best, 10)
}

# The x ticks: years past three years, months every 3 or 6 between one and
# three, every month under one (never more than `nmax`); `at` limits them to
# given dates (a bar chart's dates). January labels carry the year («ene-26»),
# the other months stand bare («abr»); with no January, the first carries it.
.cws_xticks <- function(from, to, nmax, at = NULL) {
  span <- as.numeric(to - from) / 365.25
  mi <- function(x) as.integer(format(x, "%Y")) * 12L + as.integer(format(x, "%m")) - 1L
  months <- c("ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic")
  cand <- if (is.null(at)) {
    seq(as.Date(format(from, "%Y-%m-01")), to, by = "month")
  } else sort(unique(at))
  cand <- cand[cand >= from & cand <= to]
  if (span > 3) {
    jan <- cand[format(cand, "%m") == "01"]
    if (!length(jan)) jan <- cand[1]
    by <- 1L
    while (length(jan[seq(1, length(jan), by = by)]) > nmax) by <- by + 1L
    yrs <- as.integer(format(jan, "%Y"))
    keep <- jan[(yrs - min(yrs)) %% by == 0]
    return(list(at = keep, labels = format(keep, "%Y")))
  }
  steps <- if (span >= 1) c(3L, 6L, 12L) else c(1L, 2L, 3L, 6L)
  for (st in steps) {
    keep <- cand[mi(cand) %% st == 0L]
    if (length(keep) <= nmax && length(keep)) break
  }
  if (!length(keep)) keep <- cand[1]
  m <- as.integer(format(keep, "%m"))
  lab <- months[m]
  jan <- m == 1L
  lab[jan] <- paste0(lab[jan], "-", format(keep[jan], "%y"))
  if (!any(jan)) lab[1] <- paste0(lab[1], "-", format(keep[1], "%y"))
  list(at = keep, labels = lab)
}

# The panel (whole pixels) inside the body, and the y scale: `ylim` keeps a
# band above the top gridline for its label. With the x axis alone (the
# transparent style) there is no top label: the data's top (`top`) sits
# `room` px under the panel's top, the room the pill or the line's dot needs
# (Ale, 2026-12-12: «the plots should be closer to the main big number»).
.cws_panel <- function(f, fr, br, top = NULL, room = 0) {
  k <- f$k
  b <- fr$body
  xa <- 10 * k + 10 * k + f$axis * 1.05             # tick, gap, label
  x0 <- round(b[["x"]]); x1 <- round(b[["x"]] + b[["w"]])
  y0 <- round(b[["y"]] + xa); y1 <- round(b[["y"]] + b[["h"]] - f$axis * 0.2)
  lab_h <- f$axis * 1.25 + 8 * k
  ph <- y1 - y0
  ylim <- c(min(br), max(br) + diff(range(br)) * lab_h / (ph - lab_h))
  if (isTRUE(fr$xonly) && !is.null(top) && top > min(br)) ylim[2] <- min(br) + (top - min(br)) * ph / (ph - room)
  list(x = x0, y = y0, w = x1 - x0, h = ph, ylim = ylim, lab_h = lab_h)
}

# Gridlines and the baseline (under the data), the y labels on their
# knockouts, the ticks and the x labels (over it), as grobs in canvas units.
.cws_axis_grobs <- function(f, col, pn, br, ylab, base, xat, xlab, X, pts = NULL, xonly = FALSE) {
  k <- f$k
  Ypx <- function(v) pn$y + (v - pn$ylim[1]) / diff(pn$ylim) * pn$h
  snap <- function(y, w) if (f$type == "png") round(y) + (if (round(w) %% 2 == 1) 0.5 else 0) else y
  gw <- if (f$type == "png") max(1, round(2 * k)) else 2 * k
  bw <- if (f$type == "png") max(2, round(3 * k)) else 3 * k
  lwd <- function(px) px / 0.75
  under <- list(); over <- list()
  # the transparent style keeps the x axis alone: no gridlines, no y labels (Ale, 2026-12-12: «it is removing the
  # y axis and horizontal lines only»)
  for (v in setdiff(br, base)[!xonly]) {
    y <- snap(Ypx(v), gw)
    under[[length(under) + 1L]] <- grid::segmentsGrob(pn$x, y, pn$x + pn$w, y, default.units = "native",
                                                      name = paste0("chanwe_social_grid", length(under) + 1L),
                                                      gp = grid::gpar(col = col$grid, lwd = lwd(gw), lineend = "butt"))
  }
  yb <- snap(Ypx(base), bw)
  base_grob <- grid::segmentsGrob(pn$x, yb, pn$x + pn$w, yb, default.units = "native", name = "chanwe_social_xaxis",
                                  gp = grid::gpar(col = col$base, lwd = lwd(bw), lineend = "butt"))
  boxes <- list()
  pad <- 4 * k
  # y labels: on top of the gridline, at the left edge, on a knockout
  for (i in seq_along(br)[!xonly]) {
    y <- Ypx(br[[i]]) + (if (br[[i]] == base) bw else gw) / 2 + 5 * k
    w <- .cws_tw(ylab[[i]], "Satoshi", f$axis)
    h <- f$axis * 1.0
    b <- c(-pad, w + pad, y - pn$y, y - pn$y + h + pad)
    # the knockout only where a line passes under the label (`pts`, panel px)
    if (!is.null(pts) && !is.na(col$ground) && .cws_clear_pts(b, pts$x, pts$y) <= 4 * k)
      over[[length(over) + 1L]] <- grid::rectGrob(pn$x - pad, y, w + 2 * pad, h + pad, just = c(0, 0),
                                                  default.units = "native", gp = grid::gpar(fill = col$ground, col = NA))
    over[[length(over) + 1L]] <- grid::textGrob(ylab[[i]], pn$x, y + pad / 2 + f$axis * 0.12, just = c(0, 0),
                                                default.units = "native",
                                                gp = grid::gpar(fontfamily = "Satoshi", fontsize = f$axis, col = col$axis))
    boxes[[length(boxes) + 1L]] <- b
  }
  # ticks and x labels at the panel's bottom, the end labels kept inside
  tick <- 10 * k
  ty <- pn$y
  for (i in seq_along(xat)) {
    x <- pn$x + X(xat[[i]])
    if (f$type == "png") x <- round(x)
    over[[length(over) + 1L]] <- grid::segmentsGrob(x, ty, x, ty - tick, default.units = "native",
                                                    name = paste0("chanwe_social_xtick", i),
                                                    gp = grid::gpar(col = col$base, lwd = lwd(max(1, round(2 * k))),
                                                                    lineend = "butt"))
    w <- .cws_tw(xlab[[i]], "Satoshi", f$axis)
    xc <- min(max(x, pn$x + w / 2), pn$x + pn$w - w / 2)
    over[[length(over) + 1L]] <- grid::textGrob(xlab[[i]], xc, ty - tick - 8 * k, just = c(0.5, 1),
                                                default.units = "native", name = paste0("chanwe_social_xlabel", i),
                                                gp = grid::gpar(fontfamily = "Satoshi", fontsize = f$axis, col = col$axis))
  }
  list(under = c(under, list(base_grob)), over = over, boxes = boxes)
}

# -- the plot -------------------------------------------------------------------------------------------

# Distance from a box (x0, x1, y0, y1) to points (px, py).
.cws_clear_pts <- function(b, px, py) {
  if (!length(px)) return(Inf)
  dx <- pmax(b[[1]] - px, 0, px - b[[2]])
  dy <- pmax(b[[3]] - py, 0, py - b[[4]])
  min(sqrt(dx^2 + dy^2))
}
.cws_clear_box <- function(b, boxes) {
  if (!length(boxes)) return(Inf)
  min(vapply(boxes, function(o) {
    dx <- max(o[[1]] - b[[2]], b[[1]] - o[[2]], 0)
    dy <- max(o[[3]] - b[[4]], b[[3]] - o[[4]], 0)
    sqrt(dx^2 + dy^2)
  }, numeric(1)))
}
.cws_inside <- function(b, pw, ph, pad = 0) b[[1]] >= -pad && b[[2]] <= pw + pad && b[[3]] >= 0 && b[[4]] <= ph

# A polyline resampled every `step` px, so a steep segment is checked along its length.
.cws_dense <- function(x, y, step = 3) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]
  if (length(x) < 2L) return(list(x = x, y = y))
  out_x <- x[1]; out_y <- y[1]
  for (i in 2:length(x)) {
    n <- max(1L, ceiling(sqrt((x[i] - x[i - 1])^2 + (y[i] - y[i - 1])^2) / step))
    t <- seq_len(n) / n
    out_x <- c(out_x, x[i - 1] + (x[i] - x[i - 1]) * t); out_y <- c(out_y, y[i - 1] + (y[i] - y[i - 1]) * t)
  }
  list(x = out_x, y = out_y)
}

# The transparent style's soft shadow, as grobs in canvas units drawn under the data: each path (panel px) or box
# (`c(x0, x1, y0, y1)`, panel px) again `dy` lower, in eight widening low-alpha layers, which reads as a blur
# without a filter. `w`: each path's line width in px.
.cws_shadow <- function(pn, colour, k, paths = list(), w = numeric(0), boxes = list(), r = 0, dots = NULL) {
  dy <- .cws_fx$shadow_drop * k
  # eight layers a little wider each, at a small alpha: their edges are too faint to read as rings
  spread <- seq(.cws_fx$shadow_spread[[1]], .cws_fx$shadow_spread[[2]], length.out = .cws_fx$shadow_layers) * k
  a <- rep(.cws_fx$shadow_alpha, .cws_fx$shadow_layers)
  out <- list()
  for (j in seq_along(spread)) {
    gp <- grid::gpar(col = .cw_alpha(colour, a[[j]]), fill = NA, lineend = "round", linejoin = "round")
    for (i in seq_along(paths)) {
      gp$lwd <- (w[[i]] + spread[[j]]) / 0.75
      out[[length(out) + 1L]] <- grid::polylineGrob(pn$x + paths[[i]]$x, pn$y + paths[[i]]$y - dy,
                                                    default.units = "native", gp = gp,
                                                    name = paste0("chanwe_social_shadow", length(out) + 1L))
    }
    h <- spread[[j]] / 2
    for (b in boxes) {
      out[[length(out) + 1L]] <- grid::roundrectGrob(
        grid::unit(pn$x + b[[1]] - h, "native"), grid::unit(pn$y + b[[3]] - dy - h, "native"),
        grid::unit(b[[2]] - b[[1]] + 2 * h, "native"), grid::unit(b[[4]] - b[[3]] + 2 * h, "native"), just = c(0, 0),
        r = grid::unit(r + h, "pt"), name = paste0("chanwe_social_shadow", length(out) + 1L),
        gp = grid::gpar(fill = .cw_alpha(colour, a[[j]]), col = NA))
    }
    if (!is.null(dots)) {
      out[[length(out) + 1L]] <- grid::circleGrob(pn$x + dots$x, pn$y + dots$y - dy, r = dots$r + h,
                                                  default.units = "native",
                                                  name = paste0("chanwe_social_shadow", length(out) + 1L),
                                                  gp = grid::gpar(fill = .cw_alpha(colour, a[[j]]), col = NA))
    }
  }
  out
}

# The pill inside the chart, or a stop in words: a pill wider than the chart would be cut at the image's edge.
.cws_pill_fits <- function(w, pw) {
  if (w > pw) {
    stop(sprintf(paste0("chanwe_social_plot(): the pill does not fit: its text takes %.0f px and the chart is ",
                        "%.0f px wide. Shorten `pill`."), w, pw), call. = FALSE)
  }
  invisible(TRUE)
}

# The last-value pill, as a layer: `pb` is its box in panel px.
.cws_pill_layer <- function(pb, txt, f, col, pad, Xi, Yi) {
  ggplot2::annotate("label", x = Xi(mean(pb[1:2])), y = Yi(mean(pb[3:4])), label = txt, hjust = 0.5, vjust = 0.5,
                    family = "Satoshi", fontface = "bold", size = f$label, size.unit = "pt", fill = col$pill_bg,
                    colour = col$pill_fg, border.colour = NA, label.r = grid::unit(6 * f$k, "pt"),
                    label.padding = grid::unit(pad, "pt"))
}

# A step series as a line: each value holds until the next date, where the line rises or falls straight up or
# down (the row repeats the date with the old value first). Rows sorted by series and date.
.cws_steps <- function(d) {
  d <- d[is.finite(d$value), , drop = FALSE]
  d <- d[order(d$series, d$date), , drop = FALSE]
  out <- lapply(split(d, factor(d$series, levels = unique(d$series))), function(s) {
    n <- nrow(s)
    if (n < 2L) return(s)
    hold <- s[-1, , drop = FALSE]
    hold$value <- s$value[-n]
    r <- rbind(s, hold)
    r[order(r$date, c(rep(1L, n), rep(0L, n - 1L))), , drop = FALSE]
  })
  out <- do.call(rbind, out)
  rownames(out) <- NULL
  out
}

.cws_plot_body <- function(d, focus, note, unit, f, fr, pill = NULL, end_labels = FALSE) {
  col <- fr$col
  k <- f$k
  series <- unique(d$series)
  others <- setdiff(series, focus)
  d <- d[is.finite(d$value), , drop = FALSE]
  d <- d[order(d$series, d$date), , drop = FALSE]
  fd <- d[d$series == focus, , drop = FALSE]
  # y: 4 or 5 gridlines, zero joins when the data sit near it
  br <- .cws_ybreaks(min(d$value), max(d$value))
  base <- if (min(br) <= 0 && max(br) >= 0) 0 else min(br)
  dg <- .cws_digits(br)
  ylab <- .cws_minus(chanwe_format_number(br, digits = dg))
  ylab[length(ylab)] <- .cws_minus(chanwe_format_number(max(br), digits = dg, suffix = .cws_suffix(unit)))
  ylab <- .cws_txt(ylab, f)
  xonly <- isTRUE(fr$xonly)
  r_dot <- f$label * 0.32; r_halo <- r_dot * 2
  # end labels: each series' name and last value right of its last point, in its colour (no pill)
  if (end_labels) {
    ends <- do.call(rbind, lapply(split(d, d$series), function(s) s[nrow(s), , drop = FALSE]))
    ends <- ends[match(c(focus, others), ends$series), , drop = FALSE]
    ev <- ends$value
    ends$text <- .cws_txt(paste(ends$series, .cws_minus(chanwe_format_number(ev, digits = if (max(abs(ev)) >=
      .cws_fx$end_label_whole) 0 else 1))), f)
    ends$w <- vapply(ends$text, function(t) .cws_tw(t, "Satoshi", f$label, "bold"), numeric(1))
  }
  # the data's top, or the baseline when every value sits under it (an all-negative series near zero), so the x
  # axis stays inside the image
  pn <- .cws_panel(f, fr, br, top = max(d$value, base),
                   room = if (end_labels) max(r_halo, f$label * 0.6) + 2 * k else r_halo + 2 * k)
  pw <- pn$w; ph <- pn$h; ylim <- pn$ylim
  # x: from the first date to the last, the last dot's halo (or the end labels) inside the right edge
  xr <- range(d$date)
  single <- xr[1] == xr[2]
  if (single) xr <- xr + c(-15, 15)
  x1 <- as.numeric(xr[1]); xl <- as.numeric(max(d$date))
  right <- if (end_labels) r_dot + 10 * k + max(ends$w) else r_halo
  if (end_labels && right > .cws_fx$end_label_max * pw) {
    stop(sprintf(paste0("chanwe_social_plot(): the end labels do not fit: the longest takes %.0f %% of the chart's ",
                        "width (the most is %.0f %%). Shorten the series' names."), 100 * right / pw,
                 100 * .cws_fx$end_label_max), call. = FALSE)
  }
  xlim <- c(x1, x1 + (xl - x1) * pw / (pw - right))
  X <- function(x) (as.numeric(x) - xlim[1]) / diff(xlim) * pw
  Y <- function(y) (y - ylim[1]) / diff(ylim) * ph
  Xi <- function(px) as.Date(xlim[1] + px / pw * diff(xlim), origin = "1970-01-01")
  Yi <- function(py) ylim[1] + py / ph * diff(ylim)
  # one point: its own date is the tick (the 15 days added on each side would label a month it is not in)
  xt <- if (single) .cws_xticks(max(d$date), max(d$date), f$xbreaks, at = max(d$date)) else
    .cws_xticks(xr[1], xr[2], f$xbreaks)
  lines <- lapply(split(d, d$series), function(s) .cws_dense(X(s$date), Y(s$value)))
  pts <- list(x = unlist(lapply(lines, `[[`, "x")), y = unlist(lapply(lines, `[[`, "y")))
  ax <- .cws_axis_grobs(f, col, pn, br, ylab, base, xt$at, .cws_txt(xt$labels, f), X, pts, xonly = xonly)
  # the area, then the shadow, both under the baseline (the last of `under`), so the axis stays crisp where a
  # line rests on it, as under the bars
  lift <- list()
  if (isTRUE(fr$area)) {
    area <- .cws_area_grob(pn, col$focus, X(fd$date), Y(fd$value), Y(base))
    if (!is.null(area)) lift <- list(area)
  }
  if (isTRUE(fr$shadow)) {
    fl <- fd[nrow(fd), ]
    lift <- c(lift, .cws_shadow(pn, col$shadow, k, paths = unname(lines),
                                w = ifelse(names(lines) == focus, 6 * k, 4 * k),
                                dots = list(x = X(fl$date), y = Y(fl$value), r = r_dot)))
  }
  nu <- length(ax$under)
  ax$under <- c(ax$under[-nu], lift, ax$under[nu])
  all_x <- unlist(lapply(lines, `[[`, "x")); all_y <- unlist(lapply(lines, `[[`, "y"))
  boxes <- ax$boxes
  # 1. the last value in the pill, its right edge on the plot's right edge (the last row: a step repeats its date)
  last <- fd[nrow(fd), ]
  lx <- X(last$date); ly <- Y(last$value)
  pb <- NULL; pill_clear <- NA_real_
  if (!end_labels && !isFALSE(pill)) {
  pill_txt <- .cws_txt(if (is.null(pill)) .cws_minus(.cws_value(last$value, unit)) else pill, f)
  pad <- 8 * k
  bw <- .cws_tw(pill_txt, "Satoshi", f$label, "bold") + 2 * pad
  .cws_pill_fits(bw, pw)
  bh <- f$label * 1.15 + 2 * pad
  gap <- r_halo + 4 * k
  cands <- list(above = c(pw - bw, pw, ly + gap, ly + gap + bh), below = c(pw - bw, pw, ly - gap - bh, ly - gap),
                left = c(lx - gap - bw, lx - gap, ly - bh / 2, ly + bh / 2))
  score <- function(cs) vapply(cs, function(b) min(.cws_clear_pts(b, all_x, all_y), .cws_clear_box(b, boxes),
                                                    3 * gap) + if (.cws_inside(b, pw, ph, 0)) 0 else -1e3, numeric(1))
  sc <- score(cands)
  # when the line crosses all three (a jagged series near its end, the pill on the line), the pill moves up or
  # down its right edge, half a `gap` at a time, then beside the dot shifted up or down: the nearest spot inside
  # the plot that clears the line by half `gap` wins
  if (max(sc) < 3 * k) {
    for (m in seq(1.5, 12, by = 0.5)) {
      cands[[paste0("above", m)]] <- c(pw - bw, pw, ly + m * gap, ly + m * gap + bh)
      cands[[paste0("below", m)]] <- c(pw - bw, pw, ly - m * gap - bh, ly - m * gap)
    }
    for (dy in c(1, -1)) {
      cands[[paste0("left", dy)]] <- c(lx - gap - bw, lx - gap, ly + dy * bh - bh / 2, ly + dy * bh + bh / 2)
    }
    sc <- score(cands)
    if (any(sc >= gap / 2)) sc <- as.numeric(seq_along(sc) == which(sc >= gap / 2)[1])
  }
  pb <- cands[[which.max(sc)]]
  pill_clear <- .cws_clear_pts(pb, all_x, all_y)
  boxes$pill <- pb
  }
  boxes$dot <- c(lx - r_halo, lx + r_halo, ly - r_halo, ly + r_halo)
  # 2. the one annotation: the editorial note with a 1.5 px leader
  note_layer <- NULL
  if (!is.null(note)) {
    nd <- fd[which.min(abs(as.numeric(fd$date - note$date))), ]
    nv <- if (!is.null(note$value)) note$value else nd$value
    nx <- X(note$date); ny <- Y(nv)
    ntxt <- .cws_txt(note$text, f)
    nl <- strsplit(ntxt, "\n", fixed = TRUE)[[1]]
    nw <- max(.cws_tw(nl, "Cormorant Garamond", f$note, italic = TRUE))
    nh <- length(nl) * f$note * 0.95
    g0 <- f$note * 0.33; g1 <- f$note * 1.6; g2 <- f$note * 1.8
    nc <- list(right = c(nx + g2, nx + g2 + nw, ny - nh / 2, ny + nh / 2),
               left = c(nx - g2 - nw, nx - g2, ny - nh / 2, ny + nh / 2))
    ns <- vapply(nc, function(b) min(.cws_clear_pts(b, all_x, all_y), .cws_clear_box(b, boxes), 2 * g0) +
                   (if (.cws_inside(b, pw, ph, 0)) 0 else -1e3), numeric(1))
    side <- names(nc)[which.max(ns + c(0.01, 0))]
    nb <- nc[[side]]
    boxes$note <- nb
    sg <- if (side == "right") 1 else -1
    note_layer <- list(
      ggplot2::annotate("segment", x = Xi(nx + sg * g0), xend = Xi(nx + sg * g1), y = nv, yend = nv,
                        colour = col$leader, linewidth = 1.5 * k / 2.13),
      ggplot2::annotate("text", x = Xi(nx + sg * g2), y = nv, label = ntxt, hjust = if (sg > 0) 0 else 1,
                        vjust = 0.5, colour = col$note, size = f$note, size.unit = "pt", lineheight = 0.95,
                        family = "Cormorant Garamond", fontface = "italic")
    )
  }
  # 3. direct labels: each series where its name clears the lines, the axis labels, the pill and the note
  label_layer <- list()
  if (length(series) > 1L && !end_labels) {
    for (s in c(focus, others)) {
      sd <- d[d$series == s, ]
      idx <- unique(round(seq(1, nrow(sd), length.out = min(nrow(sd), 80L))))
      axx <- X(sd$date[idx]); ayy <- Y(sd$value[idx])
      keep <- axx > 0.04 * pw & axx < 0.9 * pw
      axx <- axx[keep]; ayy <- ayy[keep]
      if (!length(axx)) { axx <- X(sd$date); ayy <- Y(sd$value) }
      txt <- .cws_txt(s, f)
      w <- .cws_tw(txt, "Satoshi", f$label, "bold"); h <- f$label * 1.1
      own <- lines[[s]]
      oth_x <- unlist(lapply(lines[names(lines) != s], `[[`, "x"))
      oth_y <- unlist(lapply(lines[names(lines) != s], `[[`, "y"))
      # the name keeps a clear gap from every line (0.6 x its height past the
      # line's half width), the pill, the note and the other names; among the
      # spots that do, the most open one wins, beside the line and to the right
      # breaking ties
      place <- function(req) {
        best <- NULL; bs <- -Inf
        for (i in seq_along(axx)) {
          under <- own$y[own$x >= axx[i] - w / 2 & own$x <= axx[i] + w / 2]
          top <- max(c(ayy[i], under)); bot <- min(c(ayy[i], under))
          cs <- list()
          for (dy in c(0, h, -h)) {
            cs[[length(cs) + 1L]] <- c(axx[i] + req, axx[i] + req + w, ayy[i] + dy - h / 2, ayy[i] + dy + h / 2)
            cs[[length(cs) + 1L]] <- c(axx[i] - req - w, axx[i] - req, ayy[i] + dy - h / 2, ayy[i] + dy + h / 2)
          }
          cs[[length(cs) + 1L]] <- c(axx[i] - w / 2, axx[i] + w / 2, top + req, top + req + h)
          cs[[length(cs) + 1L]] <- c(axx[i] - w / 2, axx[i] + w / 2, bot - req - h, bot - req)
          for (j in seq_along(cs)) {
            b <- cs[[j]]
            if (!.cws_inside(b, pw, ph)) next
            if (.cws_clear_pts(b, own$x, own$y) < req || .cws_clear_box(b, boxes) < req) next
            co <- .cws_clear_pts(b, oth_x, oth_y)
            if (co < req) next
            sco <- min(co, .cws_clear_box(b, boxes), 2.5 * h) + (if (j <= 6) 0.25 * h else 0) +
              0.4 * h * axx[i] / pw
            if (sco > bs) { bs <- sco; best <- b }
          }
        }
        best
      }
      req <- 0.6 * h + 3 * k
      best <- place(req)
      if (is.null(best)) best <- place(0.35 * h + 3 * k)
      if (is.null(best)) {
        warning(sprintf("No clear spot for the label of \"%s\"; it is left out.", s), call. = FALSE)
        next
      }
      boxes[[paste0("label_", s)]] <- best
      label_layer[[length(label_layer) + 1L]] <- ggplot2::annotate(
        "text", x = Xi(mean(best[1:2])), y = Yi(mean(best[3:4])), label = txt, hjust = 0.5, vjust = 0.5,
        colour = if (s == focus) col$focus else col$other_label, family = "Satoshi", fontface = "bold",
        size = f$label, size.unit = "pt")
    }
  }
  # lines: the context under the focus, a ground halo under the focus where it crosses them
  lw <- function(px) px / 2.13
  other_cols <- stats::setNames(rep_len(col$others, max(1L, length(others))), others)[others]
  p <- ggplot2::ggplot(mapping = ggplot2::aes(x = .data$date, y = .data$value))
  for (s in rev(others)) {
    p <- p + ggplot2::geom_line(data = d[d$series == s, ], colour = other_cols[[s]], linewidth = lw(4 * k),
                                lineend = "round", linejoin = "round")
  }
  if (length(others) && !is.na(col$ground)) {
    p <- p + ggplot2::geom_line(data = fd, colour = col$ground, linewidth = lw(11 * k), lineend = "round",
                                linejoin = "round")
  }
  dsize <- function(r) 2 * r / ggplot2::.pt
  pill_layer <- NULL
  if (!is.null(pb)) pill_layer <- .cws_pill_layer(pb, pill_txt, f, col, pad, Xi, Yi)
  end_layer <- list()
  if (end_labels) {
    # stacked from the top, each at least a line's height under the one above it, inside the panel
    h <- f$label * 1.15
    ey <- Y(ends$value)
    o <- order(-ey)
    for (j in seq_along(o)[-1]) ey[o[j]] <- min(ey[o[j]], ey[o[j - 1]] - h)
    ey <- ey + max(0, h / 2 - min(ey))
    ecol <- c(col$focus, other_cols)[match(ends$series, c(focus, others))]
    for (j in seq_len(nrow(ends))) {
      if (ends$series[j] != focus) {
        end_layer[[length(end_layer) + 1L]] <- ggplot2::annotate("point", x = ends$date[j], y = ends$value[j],
                                                                 colour = ecol[[j]], shape = 16, size = dsize(r_dot))
      }
      end_layer[[length(end_layer) + 1L]] <- ggplot2::annotate(
        "text", x = Xi(X(ends$date[j]) + r_dot + 10 * k), y = Yi(ey[j]), label = ends$text[j], hjust = 0, vjust = 0.5,
        colour = ecol[[j]], family = "Satoshi", fontface = "bold", size = f$label, size.unit = "pt")
    }
  }
  p <- p + ggplot2::geom_line(data = fd, colour = col$focus, linewidth = lw(6 * k), lineend = "round",
                              linejoin = "round") +
    label_layer + note_layer +
    ggplot2::annotate("point", x = last$date, y = last$value, colour = col$halo, alpha = 0.18, shape = 16,
                      size = dsize(r_halo)) +
    ggplot2::annotate("point", x = last$date, y = last$value, colour = col$halo, shape = 16, size = dsize(r_dot)) +
    pill_layer + end_layer +
    ggplot2::coord_cartesian(xlim = as.Date(xlim, origin = "1970-01-01"), ylim = ylim, expand = FALSE,
                             clip = "off") +
    ggplot2::theme_void(base_family = "Satoshi") +
    ggplot2::theme(plot.margin = ggplot2::margin(0, 0, 0, 0))
  list(plot = p, panel = pn, under = ax$under, over = ax$over, ybreaks = br, ylabels = ylab, xlabels = xt$labels,
       pill_clear = pill_clear)
}

# -- bars -----------------------------------------------------------------------------------------------

# Bars on a date axis in the chanwer bar grammar (geom_chanwe_col: the value
# end rounded): one series is slate with its last date in orange; two or three
# are grouped by date, the focus orange and the others slate. The focus' last
# value sits in the ink pill over its bar; each series is named over one of its
# bars where the name clears every bar, or, when no such spot exists for every
# name, the frame draws a pill legend under the header (`legend` returned).
.cws_bar_body <- function(d, focus, note, unit, f, fr, legend = FALSE, pill = NULL, signed = FALSE) {
  col <- fr$col
  k <- f$k
  d <- d[is.finite(d$value), , drop = FALSE]
  series <- unique(d$series)
  ns <- length(series)
  dates <- sort(unique(d$date))
  # colours: one series is slate with the last date orange; more, the focus orange and the others slate
  others <- setdiff(series, focus)
  fill_of <- stats::setNames(c(col$focus, col$bar_others[seq_along(others)]), c(focus, others))
  text_of <- stats::setNames(c(col$focus, col$bar_text[seq_along(others)]), c(focus, others))
  d$fill <- if (ns == 1L) ifelse(d$date == max(dates), col$focus, col$bar_single) else unname(fill_of[d$series])
  # signed bars: each bar in the colour of its sign
  if (signed) d$fill <- ifelse(d$value >= 0, col$pos, col$neg)
  # geometry in days: a group per date, a bar per series
  step <- if (length(dates) > 1L) stats::median(as.numeric(diff(dates))) else 30
  group <- 0.78 * step
  bw <- group / ns * (if (ns > 1L) 0.9 else 1)
  d$x <- as.numeric(d$date) + (match(d$series, series) - (ns + 1) / 2) * group / ns
  # y: zero always in range; 4 or 5 gridlines
  br <- .cws_ybreaks(min(d$value), max(d$value), bars = TRUE)
  dg <- .cws_digits(br)
  ylab <- .cws_minus(chanwe_format_number(br, digits = dg))
  ylab[length(ylab)] <- .cws_minus(chanwe_format_number(max(br), digits = dg, suffix = .cws_suffix(unit)))
  ylab <- .cws_txt(ylab, f)
  xonly <- isTRUE(fr$xonly)
  # the focus' last value, in the ink pill over its bar: the transparent style keeps the room for it over the top
  li <- which(d$series == focus & d$date == max(d$date[d$series == focus]))[1]
  no_pill <- isFALSE(pill)
  pill_txt <- .cws_txt(if (is.null(pill) || no_pill) .cws_minus(.cws_value(d$value[li], unit)) else pill, f)
  pad <- 8 * k
  pw_ <- .cws_tw(pill_txt, "Satoshi", f$label, "bold") + 2 * pad
  bh <- f$label * 1.15 + 2 * pad
  gap <- f$label * 0.35
  pn <- .cws_panel(f, fr, br, top = max(c(0, d$value)), room = if (no_pill) 2 * k else bh + gap + 2 * k)
  pw <- pn$w; ph <- pn$h; ylim <- pn$ylim
  if (!no_pill) .cws_pill_fits(pw_, pw)
  xlim <- range(as.numeric(dates)) + c(-0.5, 0.5) * step
  # the first bar starts right of the y labels (the top one sits above every bar); with the x axis alone, a small gap
  lw <- if (xonly) 10 * k else
    max(vapply(utils::head(ylab, -1L), function(s) .cws_tw(s, "Satoshi", f$axis), numeric(1))) + 14 * k
  xlim[1] <- xlim[1] - diff(xlim) * lw / (pw - lw)
  X <- function(x) (as.numeric(x) - xlim[1]) / diff(xlim) * pw
  Y <- function(y) (y - ylim[1]) / diff(ylim) * ph
  Xi <- function(px) as.Date(xlim[1] + px / pw * diff(xlim), origin = "1970-01-01")
  Yi <- function(py) ylim[1] + py / ph * diff(ylim)
  xt <- .cws_xticks(min(dates), max(dates), f$xbreaks, at = dates)
  ax <- .cws_axis_grobs(f, col, pn, br, ylab, 0, xt$at, .cws_txt(xt$labels, f), X, xonly = xonly)
  bars <- lapply(seq_len(nrow(d)), function(i) {
    c(X(d$x[i] - bw / 2), X(d$x[i] + bw / 2), sort(c(Y(0), Y(d$value[i]))))
  })
  bar_tip <- function(i) if (d$value[i] >= 0) bars[[i]][[4]] else bars[[i]][[3]]
  # the bars' shadow under the zero line, so the line stays crisp
  if (isTRUE(fr$shadow)) ax$under <- c(.cws_shadow(pn, col$shadow, k, boxes = bars, r = 4 * k), ax$under)
  clear <- function(b, skip = integer(0)) {
    keep <- setdiff(seq_along(bars), skip)
    if (!length(keep)) Inf else .cws_clear_box(b, bars[keep])
  }
  boxes <- ax$boxes
  # 1. the last value of the focus in the ink pill over its bar
  cx <- mean(bars[[li]][1:2]); tip <- bar_tip(li); up <- d$value[li] >= 0
  y0 <- if (up) tip + gap else tip - gap - bh
  cands <- list(c(cx - pw_ / 2, cx + pw_ / 2, y0, y0 + bh), c(bars[[li]][[2]] - pw_, bars[[li]][[2]], y0, y0 + bh),
                c(bars[[li]][[1]], bars[[li]][[1]] + pw_, y0, y0 + bh), c(pw - pw_, pw, y0, y0 + bh))
  sc <- vapply(cands, function(b) min(clear(b, li), .cws_clear_box(b, boxes), 3 * gap) +
                 (if (.cws_inside(b, pw, ph, 0)) 0 else -1e3), numeric(1))
  pb <- cands[[which.max(sc)]]
  if (!no_pill) boxes$pill <- pb
  # 2. the one note, over (or beside) the focus bar of its date
  note_layer <- NULL
  if (!is.null(note)) {
    fi <- which(d$series == focus)
    ni <- fi[which.min(abs(as.numeric(d$date[fi] - note$date)))]
    ntxt <- .cws_txt(note$text, f)
    nl <- strsplit(ntxt, "\n", fixed = TRUE)[[1]]
    nw <- max(.cws_tw(nl, "Cormorant Garamond", f$note, italic = TRUE))
    nh <- length(nl) * f$note * 0.95
    nx <- mean(bars[[ni]][1:2]); nt <- bar_tip(ni); nup <- d$value[ni] >= 0
    g0 <- f$note * 0.3; g1 <- f$note * 1.3
    sgn <- if (nup) 1 else -1
    yb <- nt + sgn * (g1 + g0)
    nc <- list(above = c(nx - nw / 2, nx + nw / 2, if (nup) yb else yb - nh, if (nup) yb + nh else yb),
               right = c(nx + g1 + g0, nx + g1 + g0 + nw, nt + sgn * g0 - nh / 2, nt + sgn * g0 + nh / 2),
               left = c(nx - g1 - g0 - nw, nx - g1 - g0, nt + sgn * g0 - nh / 2, nt + sgn * g0 + nh / 2))
    ns_ <- vapply(nc, function(b) min(clear(b), .cws_clear_box(b, boxes), 3 * g0) +
                    (if (.cws_inside(b, pw, ph * 1.04, g1)) 0 else -1e3), numeric(1))
    side <- names(nc)[which.max(ns_ + c(0.01, 0, 0))]
    nb <- nc[[side]]
    boxes$note <- nb
    ly <- Yi(nt + sgn * g0)
    note_layer <- if (side == "above") {
      list(ggplot2::annotate("segment", x = Xi(nx), xend = Xi(nx), y = ly, yend = Yi(nt + sgn * g1),
                             colour = col$leader, linewidth = 1.5 * k / 2.13),
           ggplot2::annotate("text", x = Xi(nx), y = Yi(mean(nb[3:4])), label = ntxt, hjust = 0.5, vjust = 0.5,
                             colour = col$note, size = f$note, size.unit = "pt", lineheight = 0.95,
                             family = "Cormorant Garamond", fontface = "italic"))
    } else {
      dir <- if (side == "right") 1 else -1
      list(ggplot2::annotate("segment", x = Xi(nx + dir * g0), xend = Xi(nx + dir * g1), y = ly, yend = ly,
                             colour = col$leader, linewidth = 1.5 * k / 2.13),
           ggplot2::annotate("text", x = Xi(nx + dir * (g1 + g0)), y = ly, label = ntxt,
                             hjust = if (dir > 0) 0 else 1, vjust = 0.5, colour = col$note, size = f$note,
                             size.unit = "pt", lineheight = 0.95, family = "Cormorant Garamond",
                             fontface = "italic"))
    }
  }
  # 3. names over the bars, clear of every bar by 0.6 x their height; else a legend
  label_layer <- list()
  need_legend <- FALSE
  if (ns > 1L && !legend) {
    h <- f$label * 1.1
    req <- 0.6 * h
    placed <- list()
    for (s in c(focus, others)) {
      txt <- .cws_txt(s, f)
      w <- .cws_tw(txt, "Satoshi", f$label, "bold")
      best <- NULL; bs <- -Inf
      for (i in which(d$series == s)) {
        cx <- mean(bars[[i]][1:2]); tip <- bar_tip(i)
        b <- if (d$value[i] >= 0) c(cx - w / 2, cx + w / 2, tip + req, tip + req + h) else
          c(cx - w / 2, cx + w / 2, tip - req - h, tip - req)
        if (!.cws_inside(b, pw, ph)) next
        cb <- min(clear(b), .cws_clear_box(b, c(boxes, placed)))
        if (cb < req) next
        sco <- min(cb, 3 * h) + 0.3 * h * cx / pw
        if (sco > bs) { bs <- sco; best <- b }
      }
      if (is.null(best)) { need_legend <- TRUE; break }
      placed[[s]] <- best
      label_layer[[length(label_layer) + 1L]] <- ggplot2::annotate(
        "text", x = Xi(mean(best[1:2])), y = Yi(mean(best[3:4])), label = txt, hjust = 0.5, vjust = 0.5,
        colour = text_of[[s]], family = "Satoshi", fontface = "bold", size = f$label, size.unit = "pt")
    }
  }
  if (need_legend) {
    return(list(plot = NULL, legend = list(labels = series, cols = unname(fill_of[series]))))
  }
  p <- ggplot2::ggplot(d, ggplot2::aes(x = as.Date(.data$x, origin = "1970-01-01"), y = .data$value)) +
    geom_chanwe_col(ggplot2::aes(fill = .data$fill), width = bw, position = "identity", radius = 4 * k) +
    ggplot2::scale_fill_identity() +
    label_layer + note_layer +
    (if (!no_pill) .cws_pill_layer(pb, pill_txt, f, col, pad, Xi, Yi)) +
    ggplot2::coord_cartesian(xlim = as.Date(xlim, origin = "1970-01-01"), ylim = ylim, expand = FALSE,
                             clip = "off") +
    ggplot2::theme_void(base_family = "Satoshi") +
    ggplot2::theme(plot.margin = ggplot2::margin(0, 0, 0, 0))
  list(plot = p, legend = NULL, panel = pn, under = ax$under, over = ax$over, ybreaks = br, ylabels = ylab,
       xlabels = xt$labels)
}

#' A Chart for Social Media, a Screen or a Page
#'
#' Draws dated series as a finished image in the Chanwe frame: an orange tab, a header that states the finding,
#' the chart, and a footer with the source in an orange «FUENTE» pill. One series is the focus, drawn in orange;
#' the others are slate. Each series is named at a clear spot on its line (no legend), the focus' last value sits
#' in an ink pill beside a halo dot, and at most one editorial note (an italic line with a leader) marks a point.
#' Numbers are Spanish (decimal comma, a space before the unit, a true minus «−2»).
#'
#' The axes follow The Economist, the FT and Datawrapper: the chart runs the full width; each y label sits on its
#' gridline at the left edge (on a knockout of the ground where a line passes under it), the unit only on the top
#' one; 4 or 5 gridlines on a nice step, the top one just above the data, zero included when the data cross it or
#' sit within about a fifth of it; gridlines snapped to whole pixels and a stronger baseline. Short ticks hang
#' under the baseline with the x labels centred on them (the first and the last kept inside): years for windows
#' over three years, every 3 or 6 months with the year on January (`ene-26`, `abr`, `jul`) for one to three years,
#' every month below that, at most about 6 labels on the phone formats. The focus line is about 6 px with a halo
#' of the ground under it, the others about 4 px, all with round ends.
#'
#' The header (tab, eyebrow, title, subtitle) takes at most 25 % of the height, so the chart keeps about two
#' thirds of it: a long title shrinks (one or two balanced lines) and the function warns when it still does not
#' fit. Type is sized for a phone: at 1080 px wide the title is 52 px or more, the axis 26 px, the source 22 px.
#'
#' @param data A data frame with columns `date` (Date), `series` (the label written next to each line) and
#'   `value` (numeric).
#' @param title The finding, in a sentence; a space before «%» becomes a no-break space. `NULL` (and ignored) with
#'   `style = "transparent"`, like `subtitle`, `source`, `site` and `eyebrow`.
#' @param subtitle The measure, its unit and the period.
#' @param source The source, written after the «FUENTE» pill.
#' @param focus The series drawn in orange; default the first in `data`.
#' @param note `NULL`, or `list(date = , text = )` (optionally `value =`): the one annotation, an italic note
#'   with a leader at that date on the focus series; `"\n"` breaks its lines.
#' @param unit The unit after each number (`"%"`, `"p.p."`), or `""` for none.
#' @param format One of [chanwe_social_formats()]: `"portrait"` (default), `"story"`, `"square"`, `"desktop"`,
#'   `"print"` or `"print_landscape"`; with `style = "transparent"` also `"graphic"` (1080 x 720) or
#'   `"graphic_wide"` (1080 x 540), which take only that style. The transparent style draws a PNG: not on the A4
#'   pages.
#' @param style `"C"` (default: a dark ink header band, white title), `"A"` (a light ground with the chart on a
#'   white card), `"D"` (bare, title across the width, no eyebrow), or one of two full-bleed grounds:
#'   `"obsidian"` (ink from edge to edge with the brand's dot field and sheen, dark-theme text, light slates for
#'   the other series, a white value pill) and `"orange"` («naranja a sangre»: the brand orange from edge to edge,
#'   every text, the focus and the pills white, the other series in ink, a very light white gloss from the top right).
#'   `"transparent"` draws the chart alone on a clear ground, for a social piece that carries its own ground, title
#'   and source (Ale, 2026-12-12): no card, band, tab, header or footer, no y axis and no gridlines; only the
#'   lines, the x axis and the last-value pill, with a vertical gradient under the focus line in its colour (35 %
#'   at the top to nothing at the baseline; bars take none). The data's top sits just under the image's top, with
#'   only the room the pill or the last dot needs. Its colours follow `tone`. The PNG has a real alpha channel.
#' @param site Text on the right of the footer, in mono (Radar passes `"radar.chanwe.ar"`); `NULL` for none.
#' @param eyebrow An optional mono line above the title (styles A and C), e.g. `PRECIOS · RADAR`.
#' @param kind `"line"` (default) or `"bar"`. Bars follow the chanwer bar grammar (the value end rounded, negative
#'   values below the zero line): one series is slate with its last date in orange; two or three series are
#'   grouped by date, the focus orange and the others slate, each named over one of its bars, or, when the names
#'   cannot sit clear of the bars, in a pill legend under the header. Bars take at most three series and 24 dates
#'   (36 on `desktop` and the A4 pages); more is an error. The note marks the focus bar of its date. `"step"`
#'   draws each series as steps: a value holds until the next date, where the line moves straight up or down
#'   (for a policy rate, give only the dates where it changed and a last row at the end date).
#' @param tone For `style = "transparent"`, the ground the image will sit on: `"dark"` (default; obsidian, the
#'   dusk or a photograph: an orange focus, the dark theme's light slates, a white x axis), `"light"`
#'   (the slate ground: an orange focus, a slate x axis) or `"orange"` (the brand orange: everything white). Ignored
#'   (and not checked) by the other styles.
#' @param pill The text of the last-value pill (`"$1,6 billones"`, `"4,14%"`), written as given; `NULL` (default,
#'   or `TRUE`) for the last value with its unit; `FALSE` (or a blank string) for no pill, when the piece around the
#'   chart already says the number (the end dot and the highlighted last bar stay; bars then keep no room above the
#'   tallest one). A text wider than the chart is an error.
#' @param signed For one series of bars, `TRUE` colours each bar by its sign, over the zero line: the brand's
#'   `kpi-green` up and `kpi-red` down (on the dark tones the dark theme's `signal-ok` and `signal-fail`; on orange,
#'   white up and ink down). Default `FALSE`.
#' @param end_labels For lines and steps, `TRUE` writes each series' name and last value right of its last point,
#'   in its colour («Brent 95», «WTI 89»), in place of the pill and the names along the lines. Default `FALSE`.
#'   A label wider than 60 % of the chart is an error: shorten the series' name.
#' @return An object of class `chanwe_social`: `grob` (the gTree), `plot` (the ggplot of the body), `width`,
#'   `height`, `unit`, `file` (`"png"` or `"pdf"`), `format`, `style`, `tone`, `kind` (`"plot"`), `chart`
#'   (`"line"`, `"bar"` or `"step"`), `legend` (whether bars needed the pill legend), `layout` (the header's and the body's
#'   share of the height), `frame` (the names of the frame's pieces drawn: none in the transparent style) and
#'   `colours` (the body's colours by role). Print it to draw it; save it with [chanwe_social_save()].
#' @seealso [chanwe_social_table()], [chanwe_social_save()], [chanwe_social_formats()].
#' @export
#' @examples
#' d <- data.frame(
#'   date = rep(seq(as.Date("2024-01-01"), by = "month", length.out = 24), 2),
#'   series = rep(c("IPC", "N\u00facleo"), each = 24),
#'   value = c(seq(250, 30, length.out = 24), seq(260, 28, length.out = 24))
#' )
#' \dontrun{
#' x <- chanwe_social_plot(d, "La inflaci\u00f3n baj\u00f3 al 30 %",
#'                         "IPC y n\u00facleo, interanual, %", "INDEC, IPC",
#'                         site = "radar.chanwe.ar")
#' chanwe_social_save(x, tempfile(fileext = ".png"))
#' # the chart alone, for a chanwe-post piece on obsidian
#' ipc <- d[d$series == "IPC", ]
#' g <- chanwe_social_plot(ipc, NULL, NULL, NULL, style = "transparent", tone = "dark",
#'                         format = "graphic")
#' chanwe_social_save(g, tempfile(fileext = ".png"))   # 3240 x 2160, with alpha
#' }
chanwe_social_plot <- function(data, title, subtitle, source, focus = NULL, note = NULL, unit = "%",
                               format = "portrait", style = "C", site = NULL, eyebrow = NULL,
                               kind = c("line", "bar", "step"), tone = "dark", pill = NULL, signed = FALSE,
                               end_labels = FALSE) {
  fn <- "chanwe_social_plot"
  if (!is.character(kind) || !length(kind) || !kind[[1]] %in% c("line", "bar", "step") || length(kind) > 3L) {
    stop(sprintf("%s(): `kind` must be \"line\", \"bar\" or \"step\".", fn), call. = FALSE)
  }
  kind <- kind[[1]]
  # TRUE is the default pill; FALSE or a blank string hides it; any other string is written as given
  text_pill <- is.character(pill) && length(pill) == 1L && !is.na(pill)
  if (isTRUE(pill)) pill <- NULL else if (isFALSE(pill) || (text_pill && !nzchar(trimws(pill)))) pill <- FALSE else
    if (!is.null(pill) && !text_pill) {
      stop(sprintf(paste0("%s(): `pill` must be a string, TRUE or NULL (the last value with its unit), or FALSE or ",
                          "\"\" (no pill)."), fn), call. = FALSE)
    }
  for (a in c("signed", "end_labels")) {
    v <- get(a)
    if (!is.logical(v) || length(v) != 1L || is.na(v)) {
      stop(sprintf("%s(): `%s` must be TRUE or FALSE.", fn, a), call. = FALSE)
    }
  }
  if (signed && kind != "bar") stop(sprintf("%s(): `signed` takes kind = \"bar\".", fn), call. = FALSE)
  if (end_labels && kind == "bar") stop(sprintf("%s(): `end_labels` takes lines or steps.", fn), call. = FALSE)
  d <- .cws_check(data, title, subtitle, source, unit, format, style, site, eyebrow, fn, tone)
  series <- unique(d$series[is.finite(d$value)])
  if (signed && length(series) > 1L) {
    stop(sprintf("%s(): `signed` bars take one series; `data` has %d.", fn, length(series)), call. = FALSE)
  }
  if (is.null(focus)) focus <- series[[1]]
  if (!is.character(focus) || length(focus) != 1L || !focus %in% series) {
    stop(sprintf("%s(): `focus` must be one of the series: %s.", fn, paste(series, collapse = ", ")), call. = FALSE)
  }
  if (!is.null(note)) {
    if (!is.list(note) || is.null(note$date) || is.null(note$text) || !inherits(note$date, "Date") ||
        length(note$date) != 1L) {
      stop(sprintf("%s(): `note` must be NULL or list(date = <Date>, text = <string>).", fn), call. = FALSE)
    }
    .cws_check_text(note$text, "note$text", fn)
  }
  f <- .cws_formats[[format]]
  s <- .cws_styles()[[style]]
  s$tone <- tone
  if (kind == "bar") {
    if (length(series) > 3L) {
      stop(sprintf("%s(): bars take one to three series; `data` has %d. Use kind = \"line\".", fn, length(series)),
           call. = FALSE)
    }
    nd <- length(unique(d$date[is.finite(d$value)]))
    if (nd > f$max_bars) {
      stop(sprintf("%s(): too many dates for bars (%d; the %s format takes %d): use kind = \"line\" or fewer dates.",
                   fn, nd, format, f$max_bars), call. = FALSE)
    }
  }
  if (!is.null(title)) title <- .cws_nbsp(title)
  fr <- .cws_frame(f, s, title, subtitle, source, eyebrow, site)
  legend_used <- FALSE
  if (kind == "step") d <- .cws_steps(d)
  if (kind != "bar") {
    body <- .cws_plot_body(d, focus, note, unit, f, fr, pill = pill, end_labels = end_labels)
  } else {
    r <- .cws_bar_body(d, focus, note, unit, f, fr, pill = pill, signed = signed)
    if (!is.null(r$legend)) {
      fr <- .cws_frame(f, s, title, subtitle, source, eyebrow, site, legend = r$legend)
      r <- .cws_bar_body(d, focus, note, unit, f, fr, legend = TRUE, pill = pill, signed = signed)
      legend_used <- TRUE
    }
    body <- r
  }
  x <- .cws_build("plot", f, s, fr, body, format, style)
  x$chart <- kind
  x$legend <- legend_used
  x
}

# -- the table ------------------------------------------------------------------------------------------

#' A Table for Social Media, a Screen or a Page
#'
#' Sets the latest months of a few series as a table in the Chanwe frame (see [chanwe_social_plot()] for the
#' header and the footer): one row per series, one column per month (`jul-26`), as many months as the format
#' fits (4 in a story, 5 in portrait and square, 8 on desktop, 6 and 10 on the A4 pages). Each month's top (or
#' bottom) value is highlighted in ink with white bold figures; orange is never a fill.
#'
#' @inheritParams chanwe_social_plot
#' @param data A data frame with columns `date` (Date), `series` (the row label) and `value` (numeric). Rows
#'   follow the order the series first appear in.
#' @param unit The unit, said in the subtitle; the cells show bare numbers. Kept for symmetry with
#'   [chanwe_social_plot()].
#' @param tone For `style = "transparent"`: `"dark"`, `"light"` or `"orange"` (see [chanwe_social_plot()]).
#' @param highlight `"max"` (default), `"min"` or `"none"`: which value of each month is set in ink.
#' @return An object of class `chanwe_social` (see [chanwe_social_plot()]).
#' @seealso [chanwe_social_plot()], [chanwe_social_save()].
#' @export
#' @examples
#' d <- data.frame(
#'   date = rep(seq(as.Date("2026-06-01"), by = "month", length.out = 5), 3),
#'   series = rep(c("General", "N\u00facleo", "Alimentos"), each = 5),
#'   value = c(2.1, 1.7, 1.9, 2.2, 2.4, 1.8, 1.8, 1.7, 1.5, 1.6, 2.0, 1.7, 2.0, 2.0, 2.3)
#' )
#' \dontrun{
#' x <- chanwe_social_table(d, "Los alimentos, lo que m\u00e1s sube", "IPC por rubro, mensual, %",
#'                          "INDEC, IPC")
#' chanwe_social_save(x, tempfile(fileext = ".png"))
#' }
chanwe_social_table <- function(data, title, subtitle, source, unit = "%", highlight = "max",
                                format = "portrait", style = "C", site = NULL, eyebrow = NULL, tone = "dark") {
  fn <- "chanwe_social_table"
  d <- .cws_check(data, title, subtitle, source, unit, format, style, site, eyebrow, fn, tone)
  if (!is.character(highlight) || length(highlight) != 1L || !highlight %in% c("max", "min", "none")) {
    stop(sprintf("%s(): `highlight` must be \"max\", \"min\" or \"none\".", fn), call. = FALSE)
  }
  f <- .cws_formats[[format]]
  s <- .cws_styles()[[style]]
  s$tone <- tone
  fr <- .cws_frame(f, s, if (is.null(title)) NULL else .cws_nbsp(title), subtitle, source, eyebrow, site)
  body <- .cws_table_body(d, highlight, f, fr)
  .cws_build("table", f, s, fr, body, format, style)
}

.cws_table_body <- function(d, highlight, f, fr) {
  col <- fr$col
  k <- f$k
  months <- sort(unique(d$date), decreasing = TRUE)
  months <- sort(months[seq_len(min(length(months), f$months))])
  series <- unique(d$series)
  grid_df <- expand.grid(date = months, series = series, stringsAsFactors = FALSE)
  d <- d[d$date %in% months, , drop = FALSE]
  d <- d[!duplicated(d[c("date", "series")], fromLast = TRUE), , drop = FALSE]
  t <- merge(grid_df, d, by = c("date", "series"), all.x = TRUE, sort = FALSE)
  t$value[!is.finite(t$value)] <- NA
  t$top <- FALSE
  if (highlight != "none") {
    pick <- if (highlight == "max") max else min
    t$top <- stats::ave(t$value, t$date, FUN = function(v) {
      if (all(is.na(v))) return(rep(0, length(v)))
      as.numeric(!is.na(v) & v == pick(v, na.rm = TRUE))
    }) == 1
  }
  big <- max(abs(t$value), na.rm = TRUE) >= 1000
  # a value that rounds to zero (half away from zero, as the kit rounds) loses
  # its sign: "0,0", never "-0,0"; every other value is formatted as it is
  shown <- t$value
  shown[!is.na(shown) & abs(shown) < 0.5 * 10^-(if (big) 0 else 1)] <- 0
  t$label <- ifelse(is.na(t$value), "\u2013", chanwe_format_number(shown, digits = if (big) 0 else 1))
  t$label <- .cws_txt(t$label, f)
  t$month <- factor(label_chanwe_month("es")(t$date), levels = label_chanwe_month("es")(months))
  # row labels wrap at a third of the width
  wrapped <- vapply(series, function(s) paste(.cws_wrap(s, "Satoshi", f$axis * 1.1, fr$body[["w"]] * 0.3),
                                              collapse = "\n"), character(1))
  t$row <- factor(wrapped[t$series], levels = rev(unname(wrapped)))
  row_px <- (fr$body[["h"]] - f$axis * 1.5) / length(series)
  size <- min(f$label * 1.15, row_px * 0.42)
  ggplot2::ggplot(t, ggplot2::aes(x = .data$month, y = .data$row)) +
    ggplot2::geom_tile(ggplot2::aes(fill = .data$top), width = 0.92, height = 0.86) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label, colour = .data$top), family = "Satoshi",
                       fontface = "bold", size = size, size.unit = "pt") +
    ggplot2::scale_fill_manual(values = c(`FALSE` = col$tile, `TRUE` = col$hi), guide = "none") +
    ggplot2::scale_colour_manual(values = c(`FALSE` = col$tile_fg, `TRUE` = col$hi_fg), guide = "none") +
    ggplot2::scale_x_discrete(position = "top") +
    ggplot2::scale_y_discrete(labels = function(x) .cws_txt(x, f)) +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_void(base_family = "Satoshi") +
    ggplot2::theme(
      axis.text.y = ggplot2::element_text(size = min(f$axis * 1.1, row_px * 0.4), colour = col$row_label, hjust = 0,
                                          lineheight = 0.95, margin = ggplot2::margin(r = 18 * k)),
      axis.text.x.top = ggplot2::element_text(size = f$axis, colour = col$col_label, margin = ggplot2::margin(b = 12 * k)),
      plot.margin = ggplot2::margin(0, 0, 0, 0)
    )
}

# -- saving ---------------------------------------------------------------------------------------------

#' Save a Social or Print Template
#'
#' Writes a [chanwe_social_plot()] or [chanwe_social_table()] at its format's exact size: a PNG through ragg
#' (`portrait`, `story`, `square`, `desktop`, and `graphic` and `graphic_wide` for the transparent style), or a
#' vector PDF of an A4 page (`print`, `print_landscape`) with the brand fonts embedded, the way [chanwe_save()]
#' writes one (Typst, or cairo as a fallback).
#'
#' @param x A `chanwe_social` object.
#' @param path The output path; `.png` for the screen formats, `.pdf` for the print ones.
#' @param scale For a PNG, the pixels per unit: the default 2 writes a portrait at 2160 x 2700 px with every size
#'   doubled and the layout unchanged, so it stays sharp on 3x phone screens and after Instagram's or LinkedIn's
#'   recompression; `1` writes the format's own size. The transparent style defaults to 3 (`graphic` at
#'   3240 x 2160 px), since a social piece scales it down; its area's fine dither does not compress, so a line
#'   chart is about 0.5 to 1.1 MB (bars, which take no area, under 0.1 MB). Ignored for a PDF (vector).
#' @return `path`, invisibly.
#' @export
#' @examples
#' \dontrun{
#' x <- chanwe_social_table(d, "T\u00edtulo", "Subt\u00edtulo", "INDEC")
#' chanwe_social_save(x, "tabla.png")              # 2160 x 2700
#' chanwe_social_save(x, "tabla-1x.png", scale = 1) # 1080 x 1350
#' }
chanwe_social_save <- function(x, path, scale = NULL) {
  if (!inherits(x, "chanwe_social")) {
    stop("chanwe_social_save(): `x` must come from chanwe_social_plot() or chanwe_social_table().", call. = FALSE)
  }
  if (!is.character(path) || length(path) != 1L || !nzchar(path)) {
    stop("chanwe_social_save(): `path` must be a file path.", call. = FALSE)
  }
  # the chart alone is scaled down inside a social piece: three device pixels per unit keep it sharp there
  if (is.null(scale)) scale <- if (identical(x$style, "transparent")) 3 else 2
  if (!is.numeric(scale) || length(scale) != 1L || !is.finite(scale) || scale <= 0 || scale > 4) {
    stop("chanwe_social_save(): `scale` must be a number above 0 and at most 4.", call. = FALSE)
  }
  ext <- tolower(tools::file_ext(path))
  if (ext != x$file) {
    stop(sprintf("chanwe_social_save(): the format \"%s\" writes a .%s file; `path` ends in \".%s\".",
                 x$format, x$file, ext), call. = FALSE)
  }
  chanwe_load_fonts()
  if (x$file == "png") {
    chanwe_require_package("ragg")
    # the same canvas at `scale` pixels per unit: every size scales, the layout stays
    ragg::agg_png(path, width = round(x$width * scale), height = round(x$height * scale), units = "px",
                  res = 72 * scale, background = x$background)
    on.exit(grDevices::dev.off())
    print(x)
    return(invisible(path))
  }
  invisible(.cw_save_pdf(x, path, x$width / 72, x$height / 72))
}
