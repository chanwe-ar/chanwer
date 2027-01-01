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
  expect_error(chanwe_kbl(focus_df, style = "exhibit", frame = "simple", id = "X"), "`frame`, `id`")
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

exhibit <- function(...) as.character(chanwe_kbl(..., style = "exhibit"))

test_that("a cell is text, whatever it looks like", {
  cells <- c("http://x.y // z", "- item", "+ item", "= title", "/ t: d", "1. uno", "~", "a\n\n b", "#let x = 1", "$x$ [y] *z* _w_ @r `k` <l>", "c:\\d")
  txt <- exhibit(data.frame(a = cells))
  for (want in c("[http:\\/\\/x.y \\/\\/ z]", "[\\- item]", "[\\+ item]", "[\\= title]", "[\\/ t: d]", "[1\\. uno]", "[\\~]",
                 "[a \\ b]", "[\\#let x = 1]", "[\\$x\\$ \\[y\\] \\*z\\* \\_w\\_ \\@r \\`k\\` \\<l>]", "[c:\\\\d]")) {
    expect_match(txt, want, fixed = TRUE)
  }
  # a signed figure and a decimal are not a list
  expect_match(exhibit(data.frame(a = c("-0,04", "1.5"))), "([-0,04],),\n    ([1.5],),", fixed = TRUE)
  expect_match(as.character(chanwe_kbl(data.frame(a = "x // y"))), "[x \\/\\/ y]", fixed = TRUE)
})

test_that("numbers are whole, a missing value is a dash", {
  txt <- exhibit(data.frame(a = c(1e6, 0.1 + 0.2, NA), b = c("x", NA, "NA")))
  expect_match(txt, "([1000000], [x],)", fixed = TRUE)
  expect_match(txt, "([0.3], [\u2014],)", fixed = TRUE)
  expect_match(txt, "([\u2014], [NA],)", fixed = TRUE)
  expect_match(exhibit(data.frame(f = factor("z"), d = as.Date("2026-12-01"))), "([z], [2026-12-01],)", fixed = TRUE)
})

test_that("an exhibit that cannot be drawn says why", {
  df <- data.frame(a = 1, b = 2)
  expect_error(exhibit(df[0, ]), "0 rows")
  expect_error(exhibit(data.frame()), "0 columns")
  expect_error(exhibit(df, col_widths = "1fr"), "1 values for 2 columns")
  expect_error(exhibit(df, col_aligns = rep("left", 3)), "3 values for 2 columns")
  expect_error(exhibit(df, col_aligns = "middle"), "not \"middle\"")
  expect_error(exhibit(data.frame(a = I(list(1:2)))), "is a list")
  expect_error(exhibit(stats::setNames(df, c("a", "a")), focus = "a"), "more than once")
  expect_match(exhibit(df["a"], focus = "a"), "focus: 0)", fixed = TRUE)
})

test_that("a tibble and a data.table give the same table, and are not changed", {
  df <- data.frame(a = "x", b = 2)
  want <- exhibit(df, focus = "b", fmt = list(b = function(x) "dos"))
  for (pkg in c("tibble", "data.table")) {
    skip_if_not_installed(pkg)
    d <- if (pkg == "tibble") tibble::as_tibble(df) else data.table::as.data.table(df)
    expect_identical(exhibit(d, focus = "b", fmt = list(b = function(x) "dos")), want)
    expect_identical(d$b, 2)
  }
})

test_that("the last row can be the exhibit's total, and only one", {
  txt <- exhibit(focus_df, n_total = 1, focus = "Actual")
  expect_match(txt, "rows: (\n    ([IPC], [2,17], [1,52],),\n  ),\n  total: ([EMAE], [0,96], [-0,04],),\n  focus: 2)", fixed = TRUE)
  expect_error(exhibit(focus_df, n_total = 2), "one total row at most")
  expect_error(exhibit(focus_df[1, ], n_total = 1), "no row above")
})

test_that("a hyphen before a question mark keeps both", {
  one <- function(x) as.character(chanwe_kbl(data.frame(a = x)))
  expect_match(one("2020-?"), "[2020\\-?]", fixed = TRUE)
  expect_match(one("-?"), "[\\-?]", fixed = TRUE)
  expect_match(one("2020--?"), "[2020--?]", fixed = TRUE)
  expect_match(exhibit(data.frame(a = "2020-?")), "[2020\\-?]", fixed = TRUE)
})
