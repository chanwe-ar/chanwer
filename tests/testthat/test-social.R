# chanwe_social_plot() / chanwe_social_table() (Radar Task 311): argument
# checks, the formats table, every format x style x kind drawn and saved at
# its size, the header and body shares, and golden images of the screen
# formats (macOS only: the PNG bytes depend on the platform's FreeType).

social_fixture <- function(kind) {
  d <- utils::read.csv(testthat::test_path("fixtures", sprintf("social-%s.csv", kind)), encoding = "UTF-8",
                       stringsAsFactors = FALSE)
  d$date <- as.Date(d$date)
  d
}

social_args <- function(kind) {
  if (kind == "plot") {
    d <- social_fixture("plot")
    ipc <- d[d$series == "IPC", ]
    peak <- ipc[which.max(ipc$value), ]
    list(data = d, title = "La inflaci\u00f3n se fren\u00f3 cerca del 33 %",
         subtitle = "IPC y n\u00facleo, variaci\u00f3n interanual, %. \u00daltimo dato: oct-26", source = "INDEC, IPC",
         note = list(date = peak$date, text = "pico: 289 %\nen abr-24"), site = "radar.chanwe.ar",
         eyebrow = "Precios \u00b7 Radar PREP001")
  } else {
    list(data = social_fixture("table"), title = "Los estacionales, lo que m\u00e1s sube",
         subtitle = "IPC por rubro, variaci\u00f3n mensual, %. Resaltado, el mayor del mes", source = "INDEC, IPC",
         site = "radar.chanwe.ar", eyebrow = "Precios \u00b7 Radar")
  }
}

social_make <- function(kind, format, style) {
  a <- c(social_args(kind), list(format = format, style = style))
  do.call(if (kind == "plot") chanwe_social_plot else chanwe_social_table, a)
}

skip_without_social <- function() {
  skip_if_not_installed("ragg")
  skip_if_not_installed("systemfonts")
  skip_if_not_installed("png")
  chanwe_load_fonts()
  fams <- systemfonts::registry_fonts()$family
  skip_if_not(all(c("Satoshi", "Cormorant Garamond") %in% fams), "brand fonts not registered")
}

# The framed formats; `graphic` and `graphic_wide` take only the transparent style.
framed_formats <- function() {
  fm <- chanwe_social_formats()
  fm[!fm$format %in% c("graphic", "graphic_wide"), ]
}

test_that("the formats table lists the eight canvases", {
  f <- chanwe_social_formats()
  expect_s3_class(f, "data.frame")
  expect_identical(f$format, c("portrait", "story", "square", "desktop", "print", "print_landscape", "graphic",
                               "graphic_wide"))
  expect_identical(c(f$width[f$format == "graphic"], f$height[f$format == "graphic"]), c(1080, 720))
  expect_identical(c(f$width[f$format == "graphic_wide"], f$height[f$format == "graphic_wide"]), c(1080, 540))
  f <- framed_formats()
  expect_identical(f$width[f$format == "portrait"], 1080)
  expect_identical(f$height[f$format == "portrait"], 1350)
  expect_identical(f$height[f$format == "story"], 1920)
  expect_identical(f$safe_top[f$format == "story"], 170)
  expect_identical(f$safe_bottom[f$format == "story"], 200)
  expect_identical(f$width[f$format == "desktop"] / f$height[f$format == "desktop"], 16 / 9)
  expect_identical(f$file, c(rep("png", 4), rep("pdf", 2)))
  expect_identical(f$unit, c(rep("px", 4), rep("pt", 2)))
  # A4 in pt
  expect_equal(f$width[f$format == "print"], 595.28)
  expect_equal(f$height[f$format == "print"], 841.89)
})

test_that("the arguments are checked with clear errors", {
  a <- social_args("plot")
  d <- a$data
  expect_error(chanwe_social_plot(list(), "t", "s", "f"), "must be a data frame")
  expect_error(chanwe_social_plot(d[, c("date", "value")], "t", "s", "f"), "missing: series")
  expect_error(chanwe_social_plot(d[0, ], "t", "s", "f"), "no rows")
  bad <- d; bad$date <- as.character(bad$date)
  expect_error(chanwe_social_plot(bad, "t", "s", "f"), "must be a Date")
  bad <- d; bad$value <- as.character(bad$value)
  expect_error(chanwe_social_plot(bad, "t", "s", "f"), "must be numeric")
  bad <- d; bad$value <- NA_real_
  expect_error(chanwe_social_plot(bad, "t", "s", "f"), "no finite value")
  expect_error(chanwe_social_plot(d, "", "s", "f"), "`title` must be")
  expect_error(chanwe_social_plot(d, "t", NULL, "f"), "`subtitle` must be")
  expect_error(chanwe_social_plot(d, "t", "s", c("a", "b")), "`source` must be")
  expect_error(chanwe_social_plot(d, "t", "s", "f", format = "reel"), "unknown `format` \"reel\"")
  expect_error(chanwe_social_plot(d, "t", "s", "f", style = "B"), "unknown `style` \"B\"")
  expect_error(chanwe_social_plot(d, "t", "s", "f", focus = "PBI"), "`focus` must be one of the series")
  expect_error(chanwe_social_plot(d, "t", "s", "f", note = list(text = "x")), "`note` must be NULL")
  expect_error(chanwe_social_plot(d, "t", "s", "f", note = list(date = "2024-01-01", text = "x")), "`note` must")
  expect_error(chanwe_social_plot(d, "t", "s", "f", site = 1), "`site` must be")
  expect_error(chanwe_social_table(social_fixture("table"), "t", "s", "f", highlight = "top"),
               "`highlight` must be")
  expect_error(chanwe_social_save(list(), "x.png"), "must come from")
})

test_that("chanwe_social_save() refuses an extension the format does not write", {
  skip_without_social()
  x <- social_make("table", "square", "D")
  expect_error(chanwe_social_save(x, file.path(tempdir(), "x.pdf")), "writes a .png file")
  y <- social_make("table", "print", "D")
  expect_error(chanwe_social_save(y, file.path(tempdir(), "y.png")), "writes a .pdf file")
})

test_that("every format, style and kind draws and saves at its size", {
  skip_without_social()
  fm <- framed_formats()
  for (i in seq_len(nrow(fm))) for (style in c("A", "C", "D", "obsidian", "orange"))
    for (kind in c("plot", "table")) {
    info <- paste(kind, fm$format[i], style)
    x <- social_make(kind, fm$format[i], style)
    expect_s3_class(x, "chanwe_social")
    expect_identical(x$kind, kind, info = info)
    expect_identical(x$format, fm$format[i], info = info)
    expect_s3_class(x$grob, "gTree")
    # the header within 25 % of the height, the body about two thirds or more
    expect_lte(x$layout$header, 0.25)
    expect_gte(x$layout$body, 0.64)
    path <- tempfile(fileext = paste0(".", fm$file[i]))
    if (fm$file[i] == "png") {
      chanwe_social_save(x, path, scale = 1)
      img <- png::readPNG(path)
      expect_identical(dim(img)[2:1], as.integer(c(fm$width[i], fm$height[i])), info = info)
    } else {
      if (is.null(.cw_typst())) suppressWarnings(chanwe_social_save(x, path)) else chanwe_social_save(x, path)
      expect_identical(readBin(path, "raw", 4L), charToRaw("%PDF"), info = info)
    }
    unlink(path)
  }
})

test_that("a print page is a vector PDF with the brand fonts embedded", {
  skip_without_social()
  skip_if(is.null(.cw_typst()), "no Typst: the PDF falls back to cairo and the system's fonts")
  pdffonts <- Sys.which("pdffonts")
  skip_if(!nzchar(pdffonts), "pdffonts (poppler) not installed")
  path <- tempfile(fileext = ".pdf")
  chanwe_social_save(social_make("plot", "print", "C"), path)
  out <- system2(pdffonts, shQuote(path), stdout = TRUE)
  for (font in c("Satoshi", "SchibstedGrotesk", "JetBrainsMono", "CormorantGaramond")) {
    row <- grep(font, out, value = TRUE)
    expect_true(length(row) > 0, info = font)
    expect_true(all(grepl("\\byes\\b", row)), info = font)
  }
})

test_that("the plot reads the data: focus, last-value pill, labels and Spanish numbers", {
  skip_without_social()
  x <- social_make("plot", "portrait", "C")
  layers <- vapply(x$plot$layers, function(l) class(l$geom)[1], character(1))
  expect_true("GeomLabel" %in% layers)
  labels <- unlist(lapply(x$plot$layers, function(l) l$aes_params$label))
  expect_true("33,1\u00a0%" %in% labels)
  expect_true(all(c("IPC", "N\u00facleo") %in% labels))
  # y labels on the gridlines, the unit only on the top one
  expect_identical(x$axes$y, c("0", "100", "200", "300\u00a0%"))
  expect_identical(x$axes$breaks, c(0, 100, 200, 300))
  expect_identical(x$axes$x, c("2022", "2023", "2024", "2025", "2026"))
  # one series: no name on the line
  d <- social_fixture("plot")
  y <- chanwe_social_plot(d[d$series == "IPC", ], "t", "s", "f")
  labels <- unlist(lapply(y$plot$layers, function(l) l$aes_params$label))
  expect_false("IPC" %in% labels)
})

test_that("the table takes the latest months and highlights each month's top value", {
  skip_without_social()
  x <- social_make("table", "story", "C")
  t <- x$plot$data
  expect_identical(levels(t$month), c("jul-26", "ago-26", "sep-26", "oct-26"))
  expect_identical(levels(t$row)[length(levels(t$row))], "General")
  expect_true(all(vapply(split(t, t$month), function(m) any(m$top), logical(1))))
  for (m in split(t, t$month)) expect_identical(m$value[m$top], max(m$value))
  expect_identical(length(levels(social_make("table", "desktop", "C")$plot$data$month)), 8L)
  low <- chanwe_social_table(social_fixture("table"), "t", "s", "f", highlight = "min")$plot$data
  for (m in split(low, low$month)) expect_identical(m$value[m$top], min(m$value))
})

test_that("a title that cannot fit warns", {
  skip_without_social()
  long <- paste(rep("Una frase demasiado larga para cualquier encabezado", 4), collapse = " ")
  expect_warning(chanwe_social_plot(social_fixture("plot"), long, "s", "f"), "header does not fit")
})

test_that("golden images of the screen formats", {
  skip_on_cran()
  skip_on_os(c("windows", "linux", "solaris"))
  skip_without_social()
  for (format in c("portrait", "story", "square", "desktop")) for (style in c("A", "C", "D"))
    for (kind in c("plot", "table")) {
      path <- tempfile(fileext = ".png")
      chanwe_social_save(social_make(kind, format, style), path, scale = 1)
      expect_snapshot_file(path, name = sprintf("%s-%s-%s.png", kind, style, format))
    }
})

# -- bars (kind = "bar") --------------------------------------------------------------------------------

social_bar_data <- function(n_series = 3) {
  t <- social_fixture("table")
  keep <- c("General", "N\u00facleo", "Estacionales")[seq_len(n_series)]
  t[t$series %in% keep & t$date >= as.Date("2026-03-01"), ]
}

test_that("bars refuse more than three series, too many dates and an unknown kind", {
  t <- social_fixture("table")
  expect_error(chanwe_social_plot(t, "t", "s", "f", kind = "bar"), "bars take one to three series; `data` has 5")
  p <- social_fixture("plot")
  expect_error(chanwe_social_plot(p[p$series == "IPC", ], "t", "s", "f", kind = "bar"),
               "too many dates for bars \\(60; the portrait format takes 24\\)")
  ipc <- p[p$series == "IPC", ]
  expect_error(chanwe_social_plot(ipc, "t", "s", "f", kind = "bar", format = "desktop"), "takes 36")
  expect_error(chanwe_social_plot(ipc, "t", "s", "f", kind = "area"), "`kind` must be \"line\", \"bar\" or \"step\"")
})

test_that("one series: slate bars, the last date orange, its value in the pill", {
  skip_without_social()
  g <- social_bar_data(1)
  x <- chanwe_social_plot(g, "t", "s", "f", kind = "bar")
  expect_identical(x$chart, "bar")
  expect_false(x$legend)
  fills <- x$plot$data$fill
  last <- x$plot$data$date == max(g$date)
  expect_identical(unique(fills[last]), chanwe_tokens$plot$focus)
  expect_true(all(fills[!last] == chanwe_tokens$plot$slate[[3]]))
  labels <- unlist(lapply(x$plot$layers, function(l) l$aes_params$label))
  expect_true(chanwer::chanwe_format_number(g$value[last], digits = 1, suffix = "\u00a0%") %in% labels)
})

test_that("two or three series: grouped bars, named on the bars or in a pill legend", {
  skip_without_social()
  d <- social_bar_data(3)
  x <- chanwe_social_plot(d, "t", "s", "f", focus = "Estacionales", kind = "bar", format = "desktop")
  expect_false(x$legend)
  labels <- unlist(lapply(x$plot$layers, function(l) l$aes_params$label))
  expect_true(all(c("General", "N\u00facleo", "Estacionales") %in% labels))
  fills <- unique(x$plot$data$fill[x$plot$data$series == "Estacionales"])
  expect_identical(fills, chanwe_tokens$plot$focus)
  # negative values go below the zero line
  expect_true(any(x$plot$data$value < 0))
  y <- chanwe_social_plot(d, "t", "s", "f", focus = "Estacionales", kind = "bar", format = "portrait")
  expect_true(y$legend)
  kids <- vapply(y$grob$children, function(g) g$name, character(1))
  expect_true(any(grepl("text", kids)))
  path <- tempfile(fileext = ".png")
  chanwe_social_save(y, path, scale = 1)
  expect_identical(dim(png::readPNG(path))[2:1], c(1080L, 1350L))
})

test_that("a bar chart draws in every format, with its note", {
  skip_without_social()
  g <- social_bar_data(1)
  fm <- framed_formats()
  for (i in seq_len(nrow(fm))) {
    x <- chanwe_social_plot(g, "t", "s", "f", kind = "bar", format = fm$format[i],
                            note = list(date = g$date[which.max(g$value)], text = "m\u00e1ximo"))
    path <- tempfile(fileext = paste0(".", fm$file[i]))
    if (is.null(.cw_typst()) && fm$file[i] == "pdf") suppressWarnings(chanwe_social_save(x, path)) else
      chanwe_social_save(x, path)
    expect_true(file.exists(path), info = fm$format[i])
  }
})

test_that("a table never shows a negative zero", {
  skip_without_social()
  t <- social_fixture("table")
  last <- max(t$date)
  t$value[t$date == last & t$series == "General"] <- -0.03
  t$value[t$date == last & t$series == "Alimentos"] <- 2.15
  x <- chanwe_social_table(t, "t", "s", "f", format = "desktop")
  tb <- x$plot$data
  expect_false(any(tb$label == "-0,0"))
  expect_identical(tb$label[tb$date == last & tb$series == "General"], "0,0")
  # every other value keeps the kit's rounding (half away from zero)
  expect_identical(tb$label[tb$date == last & tb$series == "Alimentos"], "2,2")
})

test_that("golden images of bars", {
  skip_on_cran()
  skip_on_os(c("windows", "linux", "solaris"))
  skip_without_social()
  for (format in c("portrait", "desktop")) {
    g <- social_bar_data(1)
    x <- chanwe_social_plot(g, "La inflaci\u00f3n mensual baj\u00f3 al 2 %", "IPC, variaci\u00f3n mensual, %",
                            "INDEC, IPC", kind = "bar", format = format, site = "radar.chanwe.ar",
                            note = list(date = g$date[which.max(g$value)], text = "m\u00e1ximo"))
    path <- tempfile(fileext = ".png"); chanwe_social_save(x, path, scale = 1)
    expect_snapshot_file(path, name = sprintf("bar1-C-%s.png", format))
    y <- chanwe_social_plot(social_bar_data(3), "Los estacionales, lo que m\u00e1s sube",
                            "IPC por rubro, variaci\u00f3n mensual, %", "INDEC, IPC", focus = "Estacionales",
                            kind = "bar", format = format, site = "radar.chanwe.ar")
    path <- tempfile(fileext = ".png"); chanwe_social_save(y, path, scale = 1)
    expect_snapshot_file(path, name = sprintf("bar3-C-%s.png", format))
  }
})

# -- the full-bleed styles, the axes and the scale ------------------------------------------------------

test_that("golden images of the full-bleed styles", {
  skip_on_cran()
  skip_on_os(c("windows", "linux", "solaris"))
  skip_without_social()
  for (style in c("obsidian", "orange")) {
    for (kind in c("plot", "table")) {
      path <- tempfile(fileext = ".png")
      chanwe_social_save(social_make(kind, "portrait", style), path, scale = 1)
      expect_snapshot_file(path, name = sprintf("%s-%s-portrait.png", kind, style))
    }
    g <- social_bar_data(1)
    x <- chanwe_social_plot(g, "La inflaci\u00f3n mensual baj\u00f3 al 2 %", "IPC, variaci\u00f3n mensual, %",
                            "INDEC, IPC", kind = "bar", style = style, site = "radar.chanwe.ar")
    path <- tempfile(fileext = ".png"); chanwe_social_save(x, path, scale = 1)
    expect_snapshot_file(path, name = sprintf("bar1-%s-portrait.png", style))
  }
})

test_that("the orange style is the brand orange a sangre, everything in white", {
  st <- chanwer:::.cws_styles()$orange
  expect_identical(st$bg, chanwer:::chanwe_tokens$plot$focus)
  expect_identical(st$title, chanwer:::.cw_tk("pure-white"))
  col <- chanwer:::.cws_col("orange")
  for (role in c("axis", "note", "src", "site", "focus", "pill_bg", "src_pill", "row_label"))
    expect_identical(col[[role]], chanwer:::.cw_tk("pure-white"), info = role)
  expect_identical(st$texture, "gloss")
  gl <- chanwer:::.cws_gloss_texture(1080, 1350, 1)
  m <- as.matrix(gl$children[[1]]$raster)
  alpha <- function(x) strtoi(substr(x, 8, 9), 16L) / 255
  expect_lte(max(alpha(m)), 0.10)
  expect_gt(alpha(m[1, ncol(m)]), alpha(m[nrow(m), 1]))
})

test_that("the y axis takes 4 or 5 nice gridlines, zero when the data sit near it", {
  br <- chanwer:::.cws_ybreaks
  expect_identical(br(33, 289), c(0, 100, 200, 300))
  expect_identical(br(80, 120), c(80, 90, 100, 110, 120))
  expect_identical(br(-1.2, 5.5, bars = TRUE), c(-2, 0, 2, 4, 6))
  for (r in list(c(1, 7), c(-30, 12), c(0.2, 0.9), c(1000, 4800))) {
    b <- br(r[1], r[2])
    expect_true(length(b) %in% 4:5, info = paste(r, collapse = " "))
    expect_true(min(b) <= r[1] && max(b) >= r[2], info = paste(r, collapse = " "))
  }
  expect_identical(chanwer:::.cws_minus(c("-2", "3", "-0,5")), c("\u22122", "3", "\u22120,5"))
})

test_that("the x axis shows years, quarters or months by the window", {
  xt <- chanwer:::.cws_xticks
  long <- xt(as.Date("2021-11-01"), as.Date("2026-10-01"), 5)
  expect_identical(long$labels, c("2022", "2023", "2024", "2025", "2026"))
  mid <- xt(as.Date("2025-01-01"), as.Date("2026-10-01"), 5)
  expect_identical(mid$labels, c("ene-25", "jul", "ene-26", "jul"))
  short <- xt(as.Date("2026-01-01"), as.Date("2026-10-01"), 6)
  expect_lte(length(short$labels), 6L)
  expect_identical(short$labels[1], "ene-26")
})

test_that("chanwe_social_save() writes PNGs at twice the size by default, the layout unchanged", {
  skip_without_social()
  x <- social_make("plot", "portrait", "C")
  path <- tempfile(fileext = ".png")
  chanwe_social_save(x, path)
  expect_identical(dim(png::readPNG(path))[2:1], c(2160L, 2700L))
  chanwe_social_save(x, path, scale = 1.5)
  expect_identical(dim(png::readPNG(path))[2:1], c(1620L, 2025L))
  for (bad in list(0, -1, 5, NA_real_, "2", c(1, 2)))
    expect_error(chanwe_social_save(x, path, scale = bad), "`scale` must be")
  unlink(path)
})

# -- the transparent style (Ale, 2026-12-12) -----------------------------------------------------------

emae_fixture <- function() {
  v <- c(100, 97.6, 97.7, 98.3, 97.0, 96.1, 97.4, 97.7, 100.6, 101.3, 101.0, 101.9, 102.9, 103.3, 103.5, 105.0,
         102.0, 103.8, 103.8, 102.9, 103.7, 104.6, 104.9, 104.7, 104.4, 106.6, 106.7, 104.4, 107.1, 105.2, 104.5,
         105.0, 102.4, 102.8, 103.9)
  data.frame(date = seq(as.Date("2023-11-01"), by = "month", length.out = length(v)), series = "EMAE", value = v)
}

test_that("the transparent style takes a tone and needs no title, subtitle or source", {
  d <- emae_fixture()
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "blue"),
               "unknown `tone` \"blue\"")
  expect_error(chanwe_social_plot(d, "t", "s", "f", style = "C", format = "graphic"),
               "`graphic` takes only style = \"transparent\"")
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", format = "print"),
               "transparent style draws a PNG")
  # the framed styles still need them
  expect_error(chanwe_social_plot(d, NULL, "s", "f"), "`title` must be")
})

test_that("a transparent chart draws no frame: no ground, tab, title, subtitle or source", {
  skip_without_social()
  d <- emae_fixture()
  for (tone in c("dark", "light", "orange")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "", style = "transparent", tone = tone, format = "graphic")
    expect_s3_class(x, "chanwe_social")
    expect_identical(x$style, "transparent")
    expect_identical(x$tone, tone)
    expect_identical(x$background, "transparent")
    # the frame drew nothing: no ground, tab, eyebrow, title, subtitle, rule, pill, source or site
    expect_length(x$frame, 0L)
    expect_identical(x$layout$header, 0)
    kids <- vapply(x$grob$children, function(g) g$name, character(1))
    expect_false(any(grepl("chanwe_social_(band|gloss)", kids)), info = tone)
    # the area under the focus line: one raster, fading from the top, clear above the line
    expect_true("chanwe_social_area" %in% kids, info = tone)
    area <- x$grob$children[["chanwe_social_area"]]
    expect_s3_class(area, "rastergrob")
    rm <- as.matrix(area$raster)
    al <- matrix(grDevices::col2rgb(rm, alpha = TRUE)[4, ], nrow = nrow(rm))
    expect_gt(max(al), 70, label = tone)
    expect_lt(max(al[nrow(al), ]), 3, label = tone)
    expect_true(any(al[1, ] == 0), label = tone)
  }
  # the tones read the matching palettes
  dk <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "dark", format = "graphic")
  expect_identical(dk$colours$grid, chanwer:::.cws_col("obsidian")$grid)
  or <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "orange", format = "graphic")
  expect_identical(or$colours$focus, chanwer:::.cw_tk("pure-white"))
  lt <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "light", format = "graphic")
  expect_identical(lt$colours$focus, chanwe_tokens$plot$focus)
})

test_that("a transparent chart saves a PNG with a real alpha channel", {
  skip_without_social()
  d <- emae_fixture()
  fm <- chanwe_social_formats()
  for (format in c("graphic", "graphic_wide", "story", "portrait", "square")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "", style = "transparent", tone = "dark", format = format)
    path <- tempfile(fileext = ".png")
    chanwe_social_save(x, path, scale = 1)
    img <- png::readPNG(path)
    expect_identical(dim(img)[2:1], as.integer(unlist(fm[fm$format == format, c("width", "height")])),
                     info = format)
    expect_identical(dim(img)[3], 4L, info = format)
    # the corners are clear, the line is not
    expect_identical(img[1, 1, 4], 0, info = format)
    expect_identical(img[dim(img)[1], dim(img)[2], 4], 0, info = format)
    expect_gt(max(img[, , 4]), 0.99)
    unlink(path)
  }
})

test_that("transparent bars and tables draw on a clear ground", {
  skip_without_social()
  g <- social_bar_data(1)
  x <- chanwe_social_plot(g, NULL, NULL, NULL, kind = "bar", style = "transparent", tone = "light",
                          format = "graphic")
  kids <- vapply(x$grob$children, function(g) g$name, character(1))
  expect_false("chanwe_social_area" %in% kids)
  y <- chanwe_social_table(social_fixture("table"), NULL, NULL, NULL, style = "transparent", tone = "dark",
                           format = "graphic")
  for (z in list(x, y)) {
    path <- tempfile(fileext = ".png")
    chanwe_social_save(z, path, scale = 1)
    img <- png::readPNG(path)
    expect_identical(img[1, 1, 4], 0)
    unlink(path)
  }
})

test_that("the last-value pill clears a jagged line in every transparent format", {
  skip_without_social()
  d <- emae_fixture()
  for (format in c("graphic", "graphic_wide", "story", "portrait", "square")) for (tone in c("dark", "orange")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "\u00edndice", style = "transparent", tone = tone,
                            format = format)
    expect_gt(x$pill_clear, 0, label = paste(format, tone))
  }
})

test_that("a transparent chart keeps the x axis alone: no y axis, no y labels, no gridlines", {
  skip_without_social()
  d <- emae_fixture()
  for (format in c("graphic", "graphic_wide", "portrait")) for (tone in c("dark", "light", "orange")) {
    info <- paste(format, tone)
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "índice", style = "transparent", tone = tone,
                            format = format)
    kids <- x$grob$children
    names <- vapply(kids, function(g) g$name, character(1))
    expect_false(any(grepl("^chanwe_social_(yaxis|ylabel|yunit|grid)", names)), info = info)
    # no y value is written anywhere: only the x labels and the last-value pill carry text
    texts <- unlist(lapply(kids[vapply(kids, inherits, logical(1), "text")], `[[`, "label"))
    xl <- unlist(lapply(kids[grepl("^chanwe_social_xlabel", names)], `[[`, "label"))
    expect_true(all(grepl("índice", setdiff(texts, xl))), info = info)
    expect_true(all(c("chanwe_social_xaxis", "chanwe_social_xtick1", "chanwe_social_xlabel1") %in% names), info = info)
  }
  # the framed styles keep their gridlines
  y <- chanwe_social_plot(d, "t", "s", "f", unit = "", style = "C")
  expect_true(any(grepl("^chanwe_social_grid", vapply(y$grob$children, function(g) g$name, character(1)))))
})

test_that("a transparent chart's x axis is at full contrast, one ink per tone", {
  skip_without_social()
  d <- emae_fixture()
  ink <- c(dark = .cw_tk("pure-white"), light = .cw_tk("fg-muted"), orange = .cw_tk("pure-white"))
  for (format in c("graphic", "portrait")) for (tone in names(ink)) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "índice", style = "transparent", tone = tone,
                            format = format)
    kids <- x$grob$children
    names <- vapply(kids, function(g) g$name, character(1))
    for (g in kids[grepl("^chanwe_social_(xaxis|xtick[0-9]+|xlabel[0-9]+)$", names)]) {
      info <- paste(format, tone, g$name)
      rgba <- grDevices::col2rgb(g$gp$col, alpha = TRUE)
      expect_equal(unname(rgba[4, 1]), 255, info = info)
      expect_equal(unname(rgba[1:3, 1]), unname(grDevices::col2rgb(ink[[tone]])[, 1]), info = info)
    }
  }
})

# -- the transparent gallery: top trim, pill text, signed bars, steps, end labels (Ale, 2026-12-12) ------------

ylim_of <- function(x) x$plot$coordinates$limits$y
layer_labels <- function(x) {
  unlist(lapply(x$plot$layers, function(l) c(as.character(l$aes_params$label), as.character(l$data$label))))
}

test_that("a transparent chart starts its data near the top of the image", {
  skip_without_social()
  d <- emae_fixture()
  for (format in c("graphic", "graphic_wide", "portrait", "story", "square")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "índice", style = "transparent", format = format)
    yl <- ylim_of(x)
    ph <- x$plot$coordinates$limits
    # the top of the data within the pill's or the dot's room of the panel's top: under 8 % of the scale
    expect_gt((max(d$value) - yl[1]) / diff(yl), 0.92, label = format)
    b <- chanwe_social_plot(transform(d[d$date >= as.Date("2025-01-01"), ], value = value - 100), NULL, NULL,
                            NULL, unit = "", kind = "bar", style = "transparent", format = format)
    yb <- ylim_of(b)
    expect_gt((max(b$plot$data$value) - yb[1]) / diff(yb), 0.8, label = format)
  }
  # the framed styles keep the band for their top label
  y <- chanwe_social_plot(d, "t", "s", "f", unit = "", style = "C")
  expect_lt((max(d$value) - ylim_of(y)[1]) / diff(ylim_of(y)), 0.92)
})

test_that("`pill` writes the last-value pill as given", {
  skip_without_social()
  d <- emae_fixture()
  x <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", pill = "103,9 puntos")
  expect_true("103,9 puntos" %in% layer_labels(x))
  b <- chanwe_social_plot(d[d$date >= as.Date("2025-01-01"), ], NULL, NULL, NULL, kind = "bar",
                          style = "transparent", pill = "$1,6 billones")
  expect_true("$1,6 billones" %in% layer_labels(b))
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", pill = 3), "pill")
})

test_that("signed bars take the colour of their sign in every tone", {
  skip_without_social()
  d <- data.frame(date = seq(as.Date("2025-01-01"), by = "month", length.out = 6), series = "Resultado",
                  value = c(300, -1500, 600, -100, 400, 1600))
  pos <- c(dark = chanwer:::.cw_tkd("signal-ok"), light = chanwer:::.cw_tk("kpi-green"),
           orange = chanwer:::.cw_tk("pure-white"))
  neg <- c(dark = chanwer:::.cw_tkd("signal-fail"), light = chanwer:::.cw_tk("kpi-red"),
           orange = chanwer:::.cw_tk("ink"))
  for (tone in names(pos)) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "", kind = "bar", signed = TRUE, style = "transparent",
                            tone = tone, format = "graphic")
    pd <- x$plot$data
    expect_identical(pd$fill[order(pd$date)], unname(ifelse(d$value >= 0, pos[[tone]], neg[[tone]])), info = tone)
    # the zero line: the baseline sits inside the panel, not at its bottom
    expect_lt(ylim_of(x)[1], 0)
  }
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, kind = "line", signed = TRUE, style = "transparent"),
               "signed")
  two <- rbind(d, transform(d, series = "Otro"))
  expect_error(chanwe_social_plot(two, NULL, NULL, NULL, kind = "bar", signed = TRUE, style = "transparent"),
               "one series")
})

test_that("a step series holds each value until the next date", {
  d <- data.frame(date = as.Date(c("2024-01-01", "2024-09-19", "2024-11-08")), series = "Fed", value = c(5.33, 4.83,
                                                                                                           4.58))
  s <- chanwer:::.cws_steps(d)
  expect_identical(s$date, as.Date(c("2024-01-01", "2024-09-19", "2024-09-19", "2024-11-08", "2024-11-08")))
  expect_identical(s$value, c(5.33, 5.33, 4.83, 4.83, 4.58))
  skip_without_social()
  x <- chanwe_social_plot(d, NULL, NULL, NULL, kind = "step", pill = "4,58%", style = "transparent",
                          format = "graphic")
  expect_identical(x$chart, "step")
  expect_true("4,58%" %in% layer_labels(x))
})

test_that("end labels name each line with its last value, in place of the pill", {
  skip_without_social()
  dt <- seq(as.Date("2025-01-01"), by = "month", length.out = 12)
  d <- rbind(data.frame(date = dt, series = "Brent", value = seq(79, 95.3, length.out = 12)),
             data.frame(date = dt, series = "WTI", value = seq(75, 89.38, length.out = 12)))
  for (tone in c("dark", "light", "orange")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "", focus = "Brent", end_labels = TRUE,
                            style = "transparent", tone = tone, format = "graphic")
    labs <- layer_labels(x)
    expect_true(all(c("Brent 95", "WTI 89") %in% labs), info = tone)
    expect_false(any(c("Brent", "WTI") %in% labs), info = tone)
    expect_true(is.na(x$pill_clear) || is.null(x$pill_clear), info = tone)
  }
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, kind = "bar", end_labels = TRUE, style = "transparent"),
               "end_labels")
})

test_that("a transparent chart lifts its series on a soft shadow and saves at three pixels per unit", {
  skip_without_social()
  d <- emae_fixture()
  for (tone in c("dark", "light", "orange")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = tone, format = "graphic")
    kids <- x$grob$children
    sh <- kids[grepl("^chanwe_social_shadow", vapply(kids, function(g) g$name, character(1)))]
    expect_gt(length(sh), 0L)
    # low alpha, in the tone's dark ink, a few px under the line
    for (g in sh) {
      a <- grDevices::col2rgb(if (is.na(g$gp$col[1])) g$gp$fill else g$gp$col, alpha = TRUE)[4, 1]
      expect_lt(a, 0.05 * 255, label = tone)
    }
    b <- chanwe_social_plot(d[d$date >= as.Date("2025-01-01"), ], NULL, NULL, NULL, kind = "bar",
                            style = "transparent", tone = tone, format = "graphic")
    expect_true(any(grepl("^chanwe_social_shadow", vapply(b$grob$children, function(g) g$name, character(1)))))
  }
  framed <- chanwe_social_plot(d, "t", "s", "f", unit = "", style = "C")
  expect_false(any(grepl("^chanwe_social_shadow", vapply(framed$grob$children, function(g) g$name, character(1)))))
  skip_if_not_installed("png")
  path <- tempfile(fileext = ".png")
  chanwe_social_save(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", format = "graphic"), path)
  expect_identical(dim(png::readPNG(path))[1:2], c(2160L, 3240L))
  chanwe_social_save(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", format = "graphic"), path,
                     scale = 1)
  expect_identical(dim(png::readPNG(path))[1:2], c(720L, 1080L))
  unlink(path)
})

test_that("the area under a step follows the steps, not the diagonals between them", {
  # a step down at x = 10: from 10 to 5, then flat to x = 20
  a <- chanwer:::.cws_area_grob(list(x = 0, y = 0), "#FD3810", c(0, 10, 10, 20), c(10, 10, 5, 5), 0)
  rm <- as.matrix(a$raster)
  al <- matrix(grDevices::col2rgb(rm, alpha = TRUE)[4, ], nrow = nrow(rm))
  ry <- 10 - (seq_len(nrow(rm)) - 0.5) / nrow(rm) * 10
  cx <- (seq_len(ncol(rm)) - 0.5) / ncol(rm) * 20
  # after the step: clear above 5, filled under it; before it: filled up to 10
  expect_true(all(al[ry > 5.2, cx > 10.5] == 0))
  expect_true(all(al[ry < 4.8 & ry > 1, cx > 10.5] > 0))
  expect_true(all(al[ry < 9.8 & ry > 6, cx < 9.5] > 0))
  skip_without_social()
  d <- data.frame(date = as.Date(c("2024-01-01", "2024-09-19", "2025-06-01")), series = "Fed",
                  value = c(5.33, 4.83, 4.58))
  x <- chanwe_social_plot(d, NULL, NULL, NULL, kind = "step", style = "transparent", format = "graphic")
  expect_true("chanwe_social_area" %in% vapply(x$grob$children, function(g) g$name, character(1)))
})

test_that("`pill = FALSE` draws no pill and bars keep no room above the tallest one", {
  skip_without_social()
  d <- data.frame(date = seq(as.Date("2025-01-01"), by = "month", length.out = 12), series = "IPC",
                  value = c(2.2, 2.4, 3.7, 2.8, 1.5, 1.6, 1.9, 1.9, 2.1, 2.3, 2.5, 2.2))
  with <- chanwe_social_plot(d, NULL, NULL, NULL, kind = "bar", style = "transparent", format = "graphic")
  for (off in list(FALSE, "")) {
    b <- chanwe_social_plot(d, NULL, NULL, NULL, kind = "bar", pill = off, style = "transparent",
                            format = "graphic")
    expect_false("2,2 %" %in% layer_labels(b))
    expect_false(any(grepl("2,2", layer_labels(b))))
    expect_gt(max(d$value) / ylim_of(b)[2], 0.98)
    expect_lt(ylim_of(b)[2], ylim_of(with)[2])
    # the last bar stays highlighted
    expect_identical(b$plot$data$fill[nrow(d)], with$plot$data$fill[nrow(d)])
  }
  l <- chanwe_social_plot(d, NULL, NULL, NULL, kind = "step", pill = FALSE, style = "transparent",
                          format = "graphic")
  expect_false(any(grepl("2,2", layer_labels(l))))
})

test_that("on dark the second series is white at 85 %, and close end labels keep apart", {
  skip_without_social()
  dt <- seq(as.Date("2025-01-01"), by = "month", length.out = 12)
  d <- rbind(data.frame(date = dt, series = "Brent", value = seq(79, 95.3, length.out = 12)),
             data.frame(date = dt, series = "WTI", value = seq(78.6, 95.0, length.out = 12)))
  x <- chanwe_social_plot(d, NULL, NULL, NULL, unit = "", focus = "Brent", end_labels = TRUE,
                          style = "transparent", tone = "dark", format = "graphic")
  expect_identical(x$colours$others[[1]], chanwer:::.cw_alpha(chanwer:::.cw_tk("pure-white"), 0.85))
  txt <- Filter(function(l) !is.null(l$aes_params$label) && l$aes_params$label %in% c("Brent 95", "WTI 95"),
                x$plot$layers)
  expect_length(txt, 2L)
  ys <- vapply(txt, function(l) l$data$y, numeric(1))
  yl <- ylim_of(x)
  f <- chanwer:::.cws_formats$graphic
  ph <- x$plot$coordinates$limits
  # in px: at least the label's line height apart (the panel is under the image's height)
  px <- abs(diff(ys)) / diff(yl) * (f$h - f$top)
  expect_gt(px, f$label * 1.0)
})

# -- the transparent chart's edges (review of 2026-12-12) ------------------------------------------------------

kid_names <- function(x) vapply(x$grob$children, function(g) g$name, character(1))
tune_line <- function(n = 24) {
  data.frame(date = seq(as.Date("2024-01-01"), by = "month", length.out = n), series = "IPC",
             value = 20 + sin(seq_len(n) / 3) * 4 + seq_len(n) / 6)
}

test_that("an all-negative line near zero keeps its x axis inside the image", {
  skip_without_social()
  d <- transform(tune_line(), value = -seq(5, 1, length.out = 24))
  for (format in c("graphic", "graphic_wide", "story")) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", format = format)
    axis <- x$grob$children[[which(kid_names(x) == "chanwe_social_xaxis")]]
    y <- as.numeric(axis$y0)
    expect_gt(y, 0, label = format)
    expect_lt(y, x$height - chanwer:::.cws_formats[[format]]$safe_top, label = format)
    # zero is the top of the scale: the line hangs under it
    expect_gt(ylim_of(x)[2], 0)
  }
})

test_that("an end label or a pill wider than the chart is refused in words", {
  skip_without_social()
  d <- tune_line()
  long <- transform(d, series = strrep("Nombre muy largo ", 4))
  expect_error(chanwe_social_plot(long, NULL, NULL, NULL, end_labels = TRUE, style = "transparent",
                                  format = "graphic"), "end labels do not fit")
  wide <- strrep("$1,6 billones ", 6)
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, pill = wide, style = "transparent", format = "graphic"),
               "pill does not fit")
  expect_error(chanwe_social_plot(d[1:12, ], NULL, NULL, NULL, pill = wide, kind = "bar", style = "transparent",
                                  format = "graphic"), "pill does not fit")
  # a hidden pill is never measured
  expect_no_error(chanwe_social_plot(d[1:12, ], NULL, NULL, NULL, pill = FALSE, kind = "bar",
                                     style = "transparent", format = "graphic"))
})

test_that("one point is labelled with its own month, and the build says nothing", {
  skip_without_social()
  d <- data.frame(date = as.Date("2026-06-20"), series = "A", value = 3)
  for (kind in c("line", "step")) {
    expect_no_message(x <- chanwe_social_plot(d, NULL, NULL, NULL, kind = kind, style = "transparent",
                                              format = "graphic"))
    expect_identical(x$axes$x, "jun-26", label = kind)
    # its tick sits under the dot, inside the image
    tick <- x$grob$children[[which(kid_names(x) == "chanwe_social_xtick1")]]
    expect_lt(as.numeric(tick$x0), x$width)
  }
})

test_that("a gap of NA is bridged, and the area still follows the line", {
  skip_without_social()
  d <- tune_line(); d$value[10:12] <- NA
  x <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", format = "graphic")
  expect_true("chanwe_social_area" %in% kid_names(x))
  focus <- x$plot$layers[[1]]$data
  expect_identical(nrow(focus), 21L)
  expect_false(anyNA(focus$value))
})

test_that("the transparent chart saves at 3 pixels per unit by default", {
  skip_without_social()
  x <- chanwe_social_plot(tune_line(), NULL, NULL, NULL, style = "transparent", format = "graphic")
  path <- tempfile(fileext = ".png"); on.exit(unlink(path))
  chanwe_social_save(x, path)
  img <- png::readPNG(path)
  expect_identical(dim(img), c(2160L, 3240L, 4L))
  expect_identical(img[1, 1, 4], 0)
  # the area's raster: one cell per device pixel down the fade at that scale
  area <- x$grob$children[[which(kid_names(x) == "chanwe_social_area")]]
  expect_equal(nrow(area$raster) / as.numeric(area$height), 3, tolerance = 0.01)
})

test_that("line shadows lie under the x axis, as the bars' do", {
  skip_without_social()
  for (kind in c("line", "step", "bar")) {
    x <- chanwe_social_plot(tune_line(12), NULL, NULL, NULL, kind = kind, style = "transparent",
                            format = "graphic")
    n <- kid_names(x)
    expect_true(any(grepl("^chanwe_social_shadow", n)), label = kind)
    expect_lt(max(grep("^chanwe_social_shadow", n)), which(n == "chanwe_social_xaxis"), label = kind)
  }
})

test_that("`tone` is checked only for the transparent style", {
  skip_without_social()
  d <- tune_line()
  expect_no_error(chanwe_social_plot(d, "t", "s", "f", tone = "blue"))
  expect_error(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", tone = "blue"),
               "\"dark\" \\(the default\\), \"light\" or \"orange\"")
})

test_that("`pill = TRUE` is the default pill, a blank string hides it, anything else names the choices", {
  skip_without_social()
  d <- tune_line()
  last <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent")
  on <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", pill = TRUE)
  expect_identical(layer_labels(on), layer_labels(last))
  for (off in list("", "   ", FALSE)) {
    x <- chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", pill = off)
    expect_length(layer_labels(x), 0L)
  }
  for (bad in list(3, NA, c("a", "b"), NA_character_)) {
    expect_error(chanwe_social_plot(d, NULL, NULL, NULL, style = "transparent", pill = bad),
                 "`pill` must be a string, TRUE or NULL .*FALSE or \"\"")
  }
})
