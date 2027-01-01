focus_df <- data.frame(Indicador = c("IPC", "EMAE"), Anterior = c("2,17", "0,96"), Actual = c("1,52", "-0,04"))
al <- c("left", "right", "right")

test_that("an exhibit's table is the format's own, with no words of its own", {
  txt <- as.character(chanwe_kbl(focus_df, style = "exhibit", col_aligns = al, col_labels = c(Actual = "Hoy #1")))
  expect_match(txt, "#chanwe-exhibit-table(", fixed = TRUE)
  expect_match(txt, "widths: (1fr, 1fr, 1fr,)", fixed = TRUE)
  expect_match(txt, "aligns: (left, right, right,)", fixed = TRUE)
  expect_match(txt, "header: ([Indicador], [Anterior], [Hoy \\#1],)", fixed = TRUE)
  expect_match(txt, "([IPC], [2,17], [1,52],)", fixed = TRUE)
  expect_no_match(txt, "focus:", fixed = TRUE)
  expect_error(chanwe_kbl(focus_df, style = "exhibit", title = "T", source = "S"), "`title`, `source`")
  expect_error(chanwe_kbl(focus_df, style = "exhibit", n_total = 1), "`n_total`")
})

test_that("focus reaches the exhibit's table as a position, and colours stay", {
  df <- data.frame(a = "x", d = -1)
  txt <- as.character(chanwe_kbl(df, style = "exhibit", focus = "d", col_colors = list(d = chanwe_col_signed())))
  expect_match(txt, "focus: 1)", fixed = TRUE)
  expect_match(txt, "text(fill: rgb(", fixed = TRUE)
})

test_that("focus marks one column of a pane, and is found by its name in the data", {
  txt <- as.character(chanwe_kbl(focus_df, focus = "Actual", title = "T", col_labels = c(Actual = "Hoy")))
  expect_match(txt, "HOY", fixed = TRUE)
  expect_length(gregexpr(", fill: _t.ink)[", txt, fixed = TRUE)[[1]], 1)
  expect_match(txt, paste0('fill: rgb("', chanwe_get_colors()[["pure-white"]], '")'), fixed = TRUE)
  expect_error(chanwe_kbl(focus_df, focus = "Hoy"), "not found in `data`")
  expect_error(chanwe_kbl(focus_df, focus = c("Actual", "Anterior")), "one column")
})

test_that("focus marks the column in the HTML tables", {
  skip_if_not_installed("gt")
  html <- gt::as_raw_html(chanwe_gt(focus_df, focus = "Actual"), inline_css = FALSE)
  expect_length(gregexpr("border-radius: 6px 6px 0 0", html, fixed = TRUE)[[1]], 1)
  expect_error(chanwe_gt(focus_df, focus = "Nada"), "not found")
  expect_error(chanwe_gt(focus_df, stub = "Indicador", focus = "Indicador"), "stub")
  skip_if_not_installed("reactable")
  x <- chanwe_reactable(data.frame(a = 1:2, d = c(-1, 1)), signed = "d", focus = "d")
  json <- as.character(jsonlite::toJSON(x$x$tag$attribs$columns, auto_unbox = TRUE, force = TRUE))
  expect_match(json, "6px 6px 0 0", fixed = TRUE)
  expect_match(json, '"fontWeight":700', fixed = TRUE)
  expect_error(chanwe_reactable(focus_df, focus = "Nada"), "not found")
})
