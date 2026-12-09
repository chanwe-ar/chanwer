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
                         note = 11.5, src = 9, months = 10, xbreaks = 9, max_bars = 36, k = 0.4)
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
    # full bleed on orange (Radar D152, Ale's exception): every text in ink
    orange = list(key = "orange", bg = orange, card = NA, card_line = NA, band = NA,
                  title = ink, sub = ink, eyebrow_col = ink, eyebrow = TRUE, texture = "none")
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
    grid = .cw_tk("rule"), base = sl[[4]], axis = .cw_tk("body-fg"), note = .cw_tk("body-fg"), leader = ink,
    pill_bg = ink, pill_fg = white, halo = orange, tile = .cw_tk("surface-slate"), tile_fg = ink, hi = ink,
    hi_fg = white, row_label = ink, col_label = .cw_tk("body-fg"), hair = .cw_tk("border-cool"),
    src_pill = orange, src_pill_fg = white, src = .cw_tk("body-fg"), site = .cw_tk("body-fg"), tab = orange,
    key_label = ink
  )
  switch(style,
    obsidian = utils::modifyList(light, list(
      # light slates of the dark theme: 6.8-12.6:1 on ink
      others = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700"), .cw_tkd("fg-subtle"), .cw_tkd("body-fg")),
      other_label = .cw_tkd("body-fg"),
      bar_single = .cw_tkd("fg-subtle"), bar_others = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700")),
      bar_text = c(.cw_tkd("ink-fg"), .cw_tkd("neutral-700")),
      grid = .cw_tkd("rule"), base = .cw_tkd("fg-subtle"), axis = .cw_tkd("fg-muted"), note = .cw_tkd("fg-muted"),
      leader = .cw_tkd("fg-muted"), pill_bg = white, pill_fg = ink, tile = .cw_tkd("canvas"), tile_fg = white,
      hi = white, hi_fg = ink, row_label = white, col_label = .cw_tkd("fg-muted"), hair = .cw_tkd("border-cool"),
      src = .cw_tkd("fg-muted"), site = .cw_tkd("fg-muted"), key_label = white
    )),
    orange = utils::modifyList(light, list(
      focus = ink, others = c(white, .cw_alpha(white, 0.7), .cw_alpha(ink, 0.45), .cw_alpha(white, 0.5)),
      other_label = ink, bar_single = white, bar_others = c(white, .cw_alpha(white, 0.6)),
      bar_text = c(ink, ink), grid = .cw_alpha(ink, 0.15), base = .cw_alpha(ink, 0.55), axis = ink, note = ink,
      leader = ink, pill_bg = ink, pill_fg = white, halo = ink, tile = .cw_alpha(white, 0.25), tile_fg = ink,
      hi = ink, hi_fg = white, row_label = ink, col_label = ink, hair = .cw_alpha(ink, 0.25), src_pill = ink,
      src_pill_fg = white, src = ink, site = ink, tab = ink, key_label = ink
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

.cws_title_family <- function() {
  reg <- if (requireNamespace("systemfonts", quietly = TRUE)) systemfonts::registry_fonts()$family else character(0)
  if ("Schibsted Grotesk SemiBold" %in% reg) "Schibsted Grotesk SemiBold" else "Schibsted Grotesk"
}

#' Formats for Social and Print Templates
#'
#' The canvases [chanwe_social_plot()] and [chanwe_social_table()] draw on: `portrait` (1080 x 1350 px, the
#' default), `story` (1080 x 1920 px, with the top 170 px and the bottom 200 px kept clear for Instagram's
#' controls), `square` (1080 x 1080 px), `desktop` (1920 x 1080 px, 16:9), and the A4 pages `print` and
#' `print_landscape` (in pt, saved as vector PDF).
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

.cws_check <- function(data, title, subtitle, source, unit, format, style, site, eyebrow, fn) {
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
  .cws_check_text(title, "title", fn)
  .cws_check_text(subtitle, "subtitle", fn)
  .cws_check_text(source, "source", fn)
  .cws_check_text(unit, "unit", fn, empty_ok = TRUE)
  .cws_check_text(site, "site", fn, null_ok = TRUE)
  .cws_check_text(eyebrow, "eyebrow", fn, null_ok = TRUE)
  if (!is.character(format) || length(format) != 1L || !format %in% names(.cws_formats)) {
    stop(sprintf("%s(): unknown `format` \"%s\"; use one of %s.", fn, paste(format, collapse = ", "),
                 paste(names(.cws_formats), collapse = ", ")), call. = FALSE)
  }
  if (!is.character(style) || length(style) != 1L || !style %in% c("A", "C", "D", "obsidian", "orange")) {
    stop(sprintf("%s(): unknown `style` \"%s\"; use \"C\" (the default), \"A\", \"D\", \"obsidian\" or \"orange\".", fn,
                 paste(style, collapse = ", ")), call. = FALSE)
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

.cws_frame <- function(f, s, title, subtitle, source, eyebrow, site, legend = NULL) {
  W <- f$w; H <- f$h; M <- f$m; k <- f$k; inner <- W - 2 * M
  tf <- .cws_title_family()
  col <- .cws_col(s$key)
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
    ly <- body_top - f$axis * 0.2
    x <- M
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
    body_top <- body_top - f$axis * 1.8
  }
  head_bottom <- f$top + hd$h + (if (band) 44 * k else 0)
  g$bg <- grid::rectGrob(0, 0, W, H, just = c(0, 0), default.units = "native",
                         gp = grid::gpar(fill = s$bg, col = NA))
  if (identical(s$texture, "band")) g$texture <- .cws_band_texture(W, H, k)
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

# Assemble the frame and the body into one gTree on a canvas of W x H native
# units. The ggplot is turned into a gtable on a throwaway ragg device of the
# canvas' size, so no Rplots.pdf is opened.
.cws_build <- function(kind, f, s, fr, body, format, style) {
  W <- f$w; H <- f$h
  tmp <- tempfile(fileext = ".png")
  ragg::agg_png(tmp, width = ceiling(W), height = ceiling(H), res = 72, units = "px")
  dev <- grDevices::dev.cur()
  on.exit({ grDevices::dev.off(dev); unlink(tmp) }, add = TRUE)
  gt <- ggplot2::ggplotGrob(body)
  b <- fr$body
  gt$vp <- grid::viewport(x = grid::unit(b[["x"]], "native"), y = grid::unit(b[["y"]], "native"),
                          width = grid::unit(b[["w"]], "native"), height = grid::unit(b[["h"]], "native"),
                          just = c(0, 0), name = "chanwe_social_body")
  g <- fr$grobs
  kids <- c(g[intersect(c("bg", "texture", "band", "card"), names(g))], list(body = gt),
            g[setdiff(names(g), c("bg", "texture", "band", "card"))])
  tree <- grid::gTree(children = do.call(grid::gList, unname(kids)), name = "chanwe_social",
                      vp = grid::viewport(xscale = c(0, W), yscale = c(0, H), name = "chanwe_social_canvas"))
  structure(list(grob = tree, plot = body, width = W, height = H, unit = f$unit, file = f$type, format = format,
                 style = style, kind = kind, background = s$bg, layout = fr$layout),
            class = "chanwe_social")
}

#' @export
print.chanwe_social <- function(x, ...) {
  grid::grid.newpage()
  grid::grid.draw(x$grob)
  invisible(x)
}

#' @export
format.chanwe_social <- function(x, ...) {
  sprintf("<chanwe_social %s: %s, style %s, %s x %s %s>", x$kind, x$format, x$style,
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

.cws_plot_body <- function(d, focus, note, unit, f, fr) {
  col <- fr$col
  k <- f$k
  series <- unique(d$series)
  others <- setdiff(series, focus)
  d <- d[is.finite(d$value), , drop = FALSE]
  d <- d[order(d$series, d$date), , drop = FALSE]
  fd <- d[d$series == focus, , drop = FALSE]
  # y: pretty breaks; zero joins the range when the data sit near it
  rng <- range(d$value)
  lo <- rng[1]; hi <- rng[2]
  if (lo > 0 && lo < 0.5 * hi) lo <- 0
  if (hi < 0 && hi > 0.5 * lo) hi <- 0
  if (lo == hi) { lo <- lo - 1; hi <- hi + 1 }
  br <- pretty(c(lo, hi), n = 4)
  ylim <- range(br) + c(-0.01, 0.06) * diff(range(br))
  base <- if (min(br) <= 0 && max(br) >= 0) 0 else min(br)
  ylab <- .cws_txt(chanwe_format_number(br, digits = .cws_digits(br), suffix = .cws_suffix(unit)), f)
  # x: whole months or years, Spanish labels
  xr <- range(d$date)
  if (xr[1] == xr[2]) xr <- xr + c(-15, 15)
  span <- as.numeric(diff(xr))
  xlim <- xr + c(-0.01, 0.025) * span
  xbr <- breaks_chanwe_period("M", n = f$xbreaks)(xr)
  # the panel in px, to place labels where they clear the lines
  pw <- fr$body[["w"]] - max(.cws_tw(ylab, "Satoshi", f$axis)) - 14 * k
  ph <- fr$body[["h"]] - f$axis * 1.2 - 12 * k
  X <- function(x) (as.numeric(x) - as.numeric(xlim[1])) / as.numeric(diff(xlim)) * pw
  Y <- function(y) (y - ylim[1]) / diff(ylim) * ph
  Xi <- function(px) xlim[1] + px / pw * as.numeric(diff(xlim))
  Yi <- function(py) ylim[1] + py / ph * diff(ylim)
  lines <- lapply(split(d, d$series), function(s) .cws_dense(X(s$date), Y(s$value)))
  all_x <- unlist(lapply(lines, `[[`, "x")); all_y <- unlist(lapply(lines, `[[`, "y"))
  boxes <- list()
  # 1. the last value in an ink pill, beside its halo dot
  last <- fd[which.max(fd$date), ]
  lx <- X(last$date); ly <- Y(last$value)
  pill_txt <- .cws_txt(.cws_value(last$value, unit), f)
  pad <- 8 * k
  bw <- .cws_tw(pill_txt, "Satoshi", f$label, "bold") + 2 * pad
  bh <- f$label * 1.15 + 2 * pad
  gap <- f$label * 0.9
  cands <- list(above = c(lx - bw, lx, ly + gap, ly + gap + bh), below = c(lx - bw, lx, ly - gap - bh, ly - gap),
                left = c(lx - gap - bw, lx - gap, ly - bh / 2, ly + bh / 2))
  sc <- vapply(cands, function(b) min(.cws_clear_pts(b, all_x, all_y), 3 * gap) +
                 if (.cws_inside(b, pw, ph, gap)) 0 else -1e3, numeric(1))
  pb <- cands[[which.max(sc)]]
  boxes$pill <- pb
  boxes$dot <- c(lx - f$label, lx + f$label, ly - f$label, ly + f$label)
  # 2. the one annotation: the editorial note with a leader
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
                   (if (.cws_inside(b, pw, ph * 1.04, g1)) 0 else -1e3), numeric(1))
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
  # 3. direct labels: each series where its name clears the lines, the pill and the note
  label_layer <- list()
  if (length(series) > 1L) {
    for (s in c(focus, others)) {
      sd <- d[d$series == s, ]
      idx <- unique(round(seq(1, nrow(sd), length.out = min(nrow(sd), 80L))))
      ax <- X(sd$date[idx]); ay <- Y(sd$value[idx])
      keep <- ax > 0.04 * pw & ax < 0.9 * pw
      ax <- ax[keep]; ay <- ay[keep]
      if (!length(ax)) { ax <- X(sd$date); ay <- Y(sd$value) }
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
        for (i in seq_along(ax)) {
          under <- own$y[own$x >= ax[i] - w / 2 & own$x <= ax[i] + w / 2]
          top <- max(c(ay[i], under)); bot <- min(c(ay[i], under))
          cs <- list()
          for (dy in c(0, h, -h)) {
            cs[[length(cs) + 1L]] <- c(ax[i] + req, ax[i] + req + w, ay[i] + dy - h / 2, ay[i] + dy + h / 2)
            cs[[length(cs) + 1L]] <- c(ax[i] - req - w, ax[i] - req, ay[i] + dy - h / 2, ay[i] + dy + h / 2)
          }
          cs[[length(cs) + 1L]] <- c(ax[i] - w / 2, ax[i] + w / 2, top + req, top + req + h)
          cs[[length(cs) + 1L]] <- c(ax[i] - w / 2, ax[i] + w / 2, bot - req - h, bot - req)
          for (j in seq_along(cs)) {
            b <- cs[[j]]
            if (!.cws_inside(b, pw, ph)) next
            if (.cws_clear_pts(b, own$x, own$y) < req || .cws_clear_box(b, boxes) < req) next
            co <- .cws_clear_pts(b, oth_x, oth_y)
            if (co < req) next
            sco <- min(co, .cws_clear_box(b, boxes), 2.5 * h) + (if (j <= 6) 0.25 * h else 0) +
              0.4 * h * ax[i] / pw
            if (sco > bs) { bs <- sco; best <- b }
          }
        }
        best
      }
      req <- 0.6 * h + 3.5 * k
      best <- place(req)
      if (is.null(best)) best <- place(0.35 * h + 3.5 * k)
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
  other_cols <- stats::setNames(rep_len(col$others, max(1L, length(others))), others)[others]
  p <- ggplot2::ggplot(mapping = ggplot2::aes(x = .data$date, y = .data$value)) +
    ggplot2::geom_hline(yintercept = setdiff(br, base), colour = col$grid, linewidth = 1.5 * k / 2.13) +
    ggplot2::geom_hline(yintercept = base, colour = col$base, linewidth = 2 * k / 2.13)
  for (s in rev(others)) {
    p <- p + ggplot2::geom_line(data = d[d$series == s, ], colour = other_cols[[s]], linewidth = 5 * k / 2.13,
                                lineend = "round", linejoin = "round")
  }
  dot <- f$label * 0.95 / ggplot2::.pt
  p <- p + ggplot2::geom_line(data = fd, colour = col$focus, linewidth = 7 * k / 2.13, lineend = "round",
                              linejoin = "round") +
    label_layer + note_layer +
    ggplot2::annotate("point", x = last$date, y = last$value, colour = col$halo, alpha = 0.18, size = dot * 2.2) +
    ggplot2::annotate("point", x = last$date, y = last$value, colour = col$halo, size = dot) +
    ggplot2::annotate("label", x = Xi(mean(pb[1:2])), y = Yi(mean(pb[3:4])), label = pill_txt, hjust = 0.5,
                      vjust = 0.5, family = "Satoshi", fontface = "bold", size = f$label, size.unit = "pt",
                      fill = col$pill_bg, colour = col$pill_fg, border.colour = NA, label.r = grid::unit(6 * k, "pt"),
                      label.padding = grid::unit(pad, "pt")) +
    ggplot2::scale_y_continuous(breaks = br, labels = ylab) +
    ggplot2::scale_x_date(breaks = xbr, labels = function(x) .cws_txt(label_chanwe_period("M")(x), f)) +
    ggplot2::coord_cartesian(xlim = xlim, ylim = ylim, expand = FALSE, clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_void(base_family = "Satoshi") +
    ggplot2::theme(
      axis.text.y = ggplot2::element_text(size = f$axis, colour = col$axis, hjust = 0,
                                          margin = ggplot2::margin(r = 14 * k)),
      axis.text.x = ggplot2::element_text(size = f$axis, colour = col$axis, margin = ggplot2::margin(t = 12 * k)),
      plot.margin = ggplot2::margin(0, 0, 0, 0)
    )
  p
}

# -- bars -----------------------------------------------------------------------------------------------

# Bars on a date axis in the chanwer bar grammar (geom_chanwe_col: the value
# end rounded): one series is slate with its last date in orange; two or three
# are grouped by date, the focus orange and the others slate. The focus' last
# value sits in the ink pill over its bar; each series is named over one of its
# bars where the name clears every bar, or, when no such spot exists for every
# name, the frame draws a pill legend under the header (`legend` returned).
.cws_bar_body <- function(d, focus, note, unit, f, fr, legend = FALSE) {
  col <- fr$col
  sl <- chanwe_tokens$plot$slate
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
  # geometry in days: a group per date, a bar per series
  step <- if (length(dates) > 1L) stats::median(as.numeric(diff(dates))) else 30
  group <- 0.78 * step
  bw <- group / ns * (if (ns > 1L) 0.9 else 1)
  d$x <- as.numeric(d$date) + (match(d$series, series) - (ns + 1) / 2) * group / ns
  # y: zero always in range, room above the tallest bar for the pill
  lo <- min(0, d$value); hi <- max(0, d$value)
  if (lo == hi) hi <- 1
  br <- pretty(c(lo, hi), n = 4)
  ylim <- range(br) + c(if (min(br) < 0) -0.02 else 0, 0.1) * diff(range(br))
  ylab <- .cws_txt(chanwe_format_number(br, digits = .cws_digits(br), suffix = .cws_suffix(unit)), f)
  xlim <- range(as.numeric(dates)) + c(-0.6, 0.6) * step
  ticks <- dates[unique(round(seq(length(dates), 1, by = -max(1, ceiling(length(dates) / f$xbreaks)))))]
  # the panel in px
  pw <- fr$body[["w"]] - max(.cws_tw(ylab, "Satoshi", f$axis)) - 14 * k
  ph <- fr$body[["h"]] - f$axis * 1.2 - 12 * k
  X <- function(x) (as.numeric(x) - xlim[1]) / diff(xlim) * pw
  Y <- function(y) (y - ylim[1]) / diff(ylim) * ph
  Xi <- function(px) as.Date(xlim[1] + px / pw * diff(xlim), origin = "1970-01-01")
  Yi <- function(py) ylim[1] + py / ph * diff(ylim)
  bars <- lapply(seq_len(nrow(d)), function(i) {
    c(X(d$x[i] - bw / 2), X(d$x[i] + bw / 2), sort(c(Y(0), Y(d$value[i]))))
  })
  bar_tip <- function(i) if (d$value[i] >= 0) bars[[i]][[4]] else bars[[i]][[3]]
  clear <- function(b, skip = integer(0)) {
    keep <- setdiff(seq_along(bars), skip)
    if (!length(keep)) Inf else .cws_clear_box(b, bars[keep])
  }
  boxes <- list()
  # 1. the last value of the focus in the ink pill over its bar
  li <- which(d$series == focus & d$date == max(d$date[d$series == focus]))[1]
  pill_txt <- .cws_txt(.cws_value(d$value[li], unit), f)
  pad <- 8 * k
  pw_ <- .cws_tw(pill_txt, "Satoshi", f$label, "bold") + 2 * pad
  bh <- f$label * 1.15 + 2 * pad
  gap <- f$label * 0.35
  cx <- mean(bars[[li]][1:2]); tip <- bar_tip(li); up <- d$value[li] >= 0
  y0 <- if (up) tip + gap else tip - gap - bh
  cands <- list(c(cx - pw_ / 2, cx + pw_ / 2, y0, y0 + bh), c(bars[[li]][[2]] - pw_, bars[[li]][[2]], y0, y0 + bh),
                c(bars[[li]][[1]], bars[[li]][[1]] + pw_, y0, y0 + bh))
  sc <- vapply(cands, function(b) min(clear(b, li), 3 * gap) + (if (.cws_inside(b, pw, ph * 1.04, gap)) 0 else -1e3),
               numeric(1))
  pb <- cands[[which.max(sc)]]
  boxes$pill <- pb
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
    ggplot2::geom_hline(yintercept = setdiff(br, 0), colour = col$grid, linewidth = 1.5 * k / 2.13) +
    geom_chanwe_col(ggplot2::aes(fill = .data$fill), width = bw, position = "identity", radius = 4 * k) +
    ggplot2::geom_hline(yintercept = 0, colour = col$base, linewidth = 2 * k / 2.13) +
    ggplot2::scale_fill_identity() +
    label_layer + note_layer +
    ggplot2::annotate("label", x = as.Date(Xi(mean(pb[1:2])), origin = "1970-01-01"), y = Yi(mean(pb[3:4])),
                      label = pill_txt, hjust = 0.5, vjust = 0.5, family = "Satoshi", fontface = "bold",
                      size = f$label, size.unit = "pt", fill = col$pill_bg, colour = col$pill_fg, border.colour = NA,
                      label.r = grid::unit(6 * k, "pt"), label.padding = grid::unit(pad, "pt")) +
    ggplot2::scale_y_continuous(breaks = br, labels = ylab) +
    ggplot2::scale_x_date(breaks = ticks, labels = function(x) .cws_txt(label_chanwe_period("M")(x), f)) +
    ggplot2::coord_cartesian(xlim = as.Date(xlim, origin = "1970-01-01"), ylim = ylim, expand = FALSE,
                             clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_void(base_family = "Satoshi") +
    ggplot2::theme(
      axis.text.y = ggplot2::element_text(size = f$axis, colour = col$axis, hjust = 0,
                                          margin = ggplot2::margin(r = 14 * k)),
      axis.text.x = ggplot2::element_text(size = f$axis, colour = col$axis, margin = ggplot2::margin(t = 12 * k)),
      plot.margin = ggplot2::margin(0, 0, 0, 0)
    )
  list(plot = p, legend = NULL)
}

#' A Chart for Social Media, a Screen or a Page
#'
#' Draws dated series as a finished image in the Chanwe frame: an orange tab, a header that states the finding,
#' the chart, and a footer with the source in an orange «FUENTE» pill. One series is the focus, drawn in orange;
#' the others are slate. Each series is named at a clear spot on its line (no legend), the focus' last value sits
#' in an ink pill beside a halo dot, and at most one editorial note (an italic line with a leader) marks a point.
#' Numbers are Spanish (decimal comma, a space before the unit); the axis reads months (`oct-26`) or years.
#'
#' The header (tab, eyebrow, title, subtitle) takes at most 25 % of the height, so the chart keeps about two
#' thirds of it: a long title shrinks (one or two balanced lines) and the function warns when it still does not
#' fit. Type is sized for a phone: at 1080 px wide the title is 52 px or more, the axis 26 px, the source 22 px.
#'
#' @param data A data frame with columns `date` (Date), `series` (the label written next to each line) and
#'   `value` (numeric).
#' @param title The finding, in a sentence; a space before «%» becomes a no-break space.
#' @param subtitle The measure, its unit and the period.
#' @param source The source, written after the «FUENTE» pill.
#' @param focus The series drawn in orange; default the first in `data`.
#' @param note `NULL`, or `list(date = , text = )` (optionally `value =`): the one annotation, an italic note
#'   with a leader at that date on the focus series; `"\n"` breaks its lines.
#' @param unit The unit after each number (`"%"`, `"p.p."`), or `""` for none.
#' @param format One of [chanwe_social_formats()]: `"portrait"` (default), `"story"`, `"square"`, `"desktop"`,
#'   `"print"` or `"print_landscape"`.
#' @param style `"C"` (default: a dark ink header band, white title), `"A"` (a light ground with the chart on a
#'   white card) or `"D"` (bare, title across the width, no eyebrow).
#' @param site Text on the right of the footer, in mono (Radar passes `"radar.chanwe.ar"`); `NULL` for none.
#' @param eyebrow An optional mono line above the title (styles A and C), e.g. `PRECIOS · RADAR`.
#' @param kind `"line"` (default) or `"bar"`. Bars follow the chanwer bar grammar (the value end rounded, negative
#'   values below the zero line): one series is slate with its last date in orange; two or three series are
#'   grouped by date, the focus orange and the others slate, each named over one of its bars, or, when the names
#'   cannot sit clear of the bars, in a pill legend under the header. Bars take at most three series and 24 dates
#'   (36 on `desktop` and the A4 pages); more is an error. The note marks the focus bar of its date.
#' @return An object of class `chanwe_social`: `grob` (the gTree), `plot` (the ggplot of the body), `width`,
#'   `height`, `unit`, `file` (`"png"` or `"pdf"`), `format`, `style`, `kind` (`"plot"`), `chart` (`"line"` or
#'   `"bar"`), `legend` (whether bars needed the pill legend) and `layout` (the header's and
#'   the body's share of the height). Print it to draw it; save it with [chanwe_social_save()].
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
#' }
chanwe_social_plot <- function(data, title, subtitle, source, focus = NULL, note = NULL, unit = "%",
                               format = "portrait", style = "C", site = NULL, eyebrow = NULL,
                               kind = c("line", "bar")) {
  fn <- "chanwe_social_plot"
  if (!is.character(kind) || !length(kind) || !kind[[1]] %in% c("line", "bar") || length(kind) > 2L) {
    stop(sprintf("%s(): `kind` must be \"line\" or \"bar\".", fn), call. = FALSE)
  }
  kind <- kind[[1]]
  d <- .cws_check(data, title, subtitle, source, unit, format, style, site, eyebrow, fn)
  series <- unique(d$series[is.finite(d$value)])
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
  fr <- .cws_frame(f, s, .cws_nbsp(title), subtitle, source, eyebrow, site)
  legend_used <- FALSE
  if (kind == "line") {
    body <- .cws_plot_body(d, focus, note, unit, f, fr)
  } else {
    r <- .cws_bar_body(d, focus, note, unit, f, fr)
    if (!is.null(r$legend)) {
      fr <- .cws_frame(f, s, .cws_nbsp(title), subtitle, source, eyebrow, site, legend = r$legend)
      r <- .cws_bar_body(d, focus, note, unit, f, fr, legend = TRUE)
      legend_used <- TRUE
    }
    body <- r$plot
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
                                format = "portrait", style = "C", site = NULL, eyebrow = NULL) {
  fn <- "chanwe_social_table"
  d <- .cws_check(data, title, subtitle, source, unit, format, style, site, eyebrow, fn)
  if (!is.character(highlight) || length(highlight) != 1L || !highlight %in% c("max", "min", "none")) {
    stop(sprintf("%s(): `highlight` must be \"max\", \"min\" or \"none\".", fn), call. = FALSE)
  }
  f <- .cws_formats[[format]]
  s <- .cws_styles()[[style]]
  fr <- .cws_frame(f, s, .cws_nbsp(title), subtitle, source, eyebrow, site)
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
#' (`portrait`, `story`, `square`, `desktop`; 1 px per unit), or a vector PDF of an A4 page (`print`,
#' `print_landscape`) with the brand fonts embedded, the way [chanwe_save()] writes one (Typst, or cairo as a
#' fallback).
#'
#' @param x A `chanwe_social` object.
#' @param path The output path; `.png` for the screen formats, `.pdf` for the print ones.
#' @return `path`, invisibly.
#' @export
#' @examples
#' \dontrun{
#' x <- chanwe_social_table(d, "T\u00edtulo", "Subt\u00edtulo", "INDEC")
#' chanwe_social_save(x, "tabla.png")
#' }
chanwe_social_save <- function(x, path) {
  if (!inherits(x, "chanwe_social")) {
    stop("chanwe_social_save(): `x` must come from chanwe_social_plot() or chanwe_social_table().", call. = FALSE)
  }
  if (!is.character(path) || length(path) != 1L || !nzchar(path)) {
    stop("chanwe_social_save(): `path` must be a file path.", call. = FALSE)
  }
  ext <- tolower(tools::file_ext(path))
  if (ext != x$file) {
    stop(sprintf("chanwe_social_save(): the format \"%s\" writes a .%s file; `path` ends in \".%s\".",
                 x$format, x$file, ext), call. = FALSE)
  }
  chanwe_load_fonts()
  if (x$file == "png") {
    chanwe_require_package("ragg")
    ragg::agg_png(path, width = x$width, height = x$height, units = "px", res = 72, background = x$background)
    on.exit(grDevices::dev.off())
    print(x)
    return(invisible(path))
  }
  invisible(.cw_save_pdf(x, path, x$width / 72, x$height / 72))
}
