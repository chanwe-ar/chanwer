#' Chanwe Table via gt (HTML)
#'
#' The HTML counterpart of [chanwe_kbl()]: a `gt` table as a v2 pane
#' (16px corners, a hairline border, no shadow) with the Chanwe header
#' grammar -- eyebrow (an orange dot and a slate mono label), Schibsted
#' Grotesk title, Satoshi subtitle and body text, JetBrains Mono column
#' labels on the tint header, JetBrains Mono tabular figures right-aligned,
#' hairline rows (the tint on hover, matching [chanwe_reactable()], no zebra
#' striping), and the source note as a mono caption.
#'
#' The function returns a regular `gt_tbl`, so every `gt` verb
#' (`gt::fmt_number()`, `gt::cols_label()`, `gt::tab_style()`, ...) can be
#' piped after it.
#'
#' Fonts: a `gt_tbl` cannot carry an HTML dependency, so the table uses the
#' brand faces the page loads: the `chanwe-brand-html` Quarto format does,
#' and so does [chanwe_reporting_css()] (both from local files, no font
#' CDN). [chanwe_reactable()] and [chanwe_highchart()] attach the fonts
#' themselves.
#'
#' @param data A data frame or tibble.
#' @param title Table title (Schibsted Grotesk, 20px).
#' @param subtitle Subtitle line rendered below the title.
#' @param eyebrow Small mono-caps label in slate after an orange dot, rendered
#'   above the title.
#' @param caption Source note at the bottom, a mono label (or the orange
#'   stamp, see `caption_style`).
#' @param stub Name of the stub/row-identifier column (passed to
#'   `gt::gt(rowname_col = )`). Rendered left-aligned in ink, medium weight.
#' @param signed Optional character vector of column names whose values are
#'   coloured by valence with the canonical signed tokens (positive green,
#'   negative vermillion, zero/NA neutral). Formatting is untouched -- pair it
#'   with `gt::fmt()` for `+x.x%` rendering.
#' @param smaller_is_better Logical. Flip the valence mapping for `signed`
#'   columns where a negative delta is good (costs, churn). Default `FALSE`.
#' @param focus Name of the column that matters: its label goes on an ink tab,
#'   its cells on white (on slate when the table is white, the default) and
#'   its values in bold. An unknown name is an error. Default `NULL`.
#' @param density `"spacious"` (default) or `"compact"` row padding.
#' @param bg Table background. Named shorthand accepted by [theme_chanwe()]
#'   (`"white"`, `"paper"`, `"sunken"`, `"slate"`, `"transparent"`) or any
#'   hex string. Default `"white"`.
#' @param caption_style `"mono"` (v2 default) or `"stamp"` (the orange stamp
#'   of chanwer 2.x). `NULL` reads `getOption("chanwer.caption_style",
#'   "mono")`.
#' @param id Optional HTML id for the table. A random id is generated when
#'   `NULL` so the scoped CSS never leaks between tables.
#'
#' @return A `gt_tbl` object.
#' @export
#'
#' @examplesIf requireNamespace("gt", quietly = TRUE)
#' df <- data.frame(
#'   metric = c("Revenue", "EBITDA", "Net income"),
#'   value = c(45.9, 12.3, 8.1),
#'   delta = c(12.4, -3.1, 5.8)
#' )
#' tbl <- chanwe_gt(
#'   df,
#'   title = "Quarterly deltas",
#'   eyebrow = "TABLE · P&L",
#'   subtitle = "USD MM and change vs. plan.",
#'   caption = "Source · Internal ledger.",
#'   stub = "metric",
#'   signed = "delta"
#' ) |>
#'   gt::fmt(columns = "delta", fns = function(x) sprintf("%+.1f%%", x))
chanwe_gt <- function(
  data,
  title = NULL,
  subtitle = NULL,
  eyebrow = NULL,
  caption = NULL,
  stub = NULL,
  signed = NULL,
  smaller_is_better = FALSE,
  density = c("spacious", "compact"),
  bg = "white",
  id = NULL,
  caption_style = NULL,
  focus = NULL
) {
  chanwe_require_package("gt")
  density <- match.arg(density)
  focus_at <- .cw_focus_at(focus, names(data), "chanwe_gt")
  if (!is.null(focus) && identical(focus, stub)) {
    stop("chanwe_gt(): `focus` cannot be the `stub` column.", call. = FALSE)
  }
  tk <- chanwe_html_tokens()
  bg <- chanwe_resolve_bg(bg)
  if (is.null(id)) {
    id <- gt::random_id()
  }
  row_pad <- if (density == "spacious") 9 else 5

  g <- gt::gt(data, id = id, rowname_col = stub)

  # Heading: eyebrow + title share the gt title slot so the eyebrow sits on
  # top of the title exactly as in chanwe_kbl() and theme_chanwe().
  if (!is.null(title) || !is.null(eyebrow) || !is.null(subtitle)) {
    ttl <- paste0(
      if (!is.null(eyebrow)) {
        sprintf(
          "<span class='chanwe-eyebrow'>%s</span>",
          chanwe_html_escape(eyebrow)
        )
      },
      if (!is.null(title)) {
        sprintf(
          "<span class='chanwe-title'>%s</span>",
          chanwe_html_escape(title)
        )
      }
    )
    g <- gt::tab_header(g, title = gt::html(ttl), subtitle = subtitle)
  }

  g <- gt::tab_options(
    g,
    table.width = gt::pct(100),
    table.font.names = c(
      "Satoshi", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "Arial",
      "sans-serif"
    ),
    table.font.size = gt::px(13),
    table.font.color = tk$fg,
    table.background.color = bg,
    heading.align = "left",
    heading.padding = gt::px(6),
    heading.border.bottom.style = "none",
    heading.border.lr.style = "none",
    # v2: the table is a pane (16px, hairline, set on the wrapper in the CSS
    # block below), so gt's own outer borders are off
    table.border.top.style = "none",
    table.border.bottom.style = "none",
    # slate rule between the heading and the column labels; a single thin
    # slate rule under the labels (gt's default 2px body-top rule is off).
    # The bottom one is restated !important in the CSS block below -- the
    # chanwe-brand extension has its own generic `thead th { border-bottom:
    # ... !important }` rule for plain markdown tables that otherwise wins
    # over this and repaints it ink instead of slate.
    # v2 tint header: the column labels sit on the tint, a hairline under
    column_labels.background.color = tk$tint,
    column_labels.border.top.style = "solid",
    column_labels.border.top.width = gt::px(1),
    column_labels.border.top.color = tk$hairline,
    column_labels.border.bottom.style = "solid",
    column_labels.border.bottom.width = gt::px(1),
    column_labels.border.bottom.color = tk$hairline,
    column_labels.padding = gt::px(8),
    column_labels.padding.horizontal = gt::px(12),
    table_body.border.top.style = "none",
    table_body.border.bottom.style = "none",
    table_body.hlines.style = "solid",
    table_body.hlines.width = gt::px(1),
    table_body.hlines.color = tk$hairline,
    # v2 pane: hairline rows only, no vertical stub divider
    stub.border.style = "none",
    stub.border.width = gt::px(0),
    data_row.padding = gt::px(row_pad),
    data_row.padding.horizontal = gt::px(12),
    # no zebra striping -- flat rows with an n100 hover tint, matching
    # chanwe_reactable()'s highlightColor
    row.striping.include_table_body = FALSE,
    row.striping.include_stub = FALSE,
    source_notes.padding = gt::px(8),
    source_notes.padding.horizontal = gt::px(12),
    source_notes.border.bottom.style = "none"
  )

  css <- sprintf(
    paste(
      # Same padding as chanwe_reactable()'s header block
      # (chanwe_html_header_tag() with a bg): 10px top / 12px sides / 12px
      # bottom -- the header text lines up with the data cells' 12px inset
      # and gets enough top clearance from the table's own top rule.
      # v2 pane: 16px corners, a hairline, no shadow on paper
      "#%1$s { border:1px solid %9$s; border-radius:%10$spx; overflow:hidden;",
      "  background:%11$s; }",
      "#%1$s .gt_table { margin:0 !important; }",
      "#%1$s .gt_heading { padding: 14px 16px 12px !important; }",
      # The one eyebrow: an orange dot, then the label in slate mono
      "#%1$s .chanwe-eyebrow { display:block; font: 500 10px/1.2 %6$s;",
      "  letter-spacing:.16em; text-transform:uppercase; color:%4$s;",
      "  margin-bottom:8px; }",
      "#%1$s .chanwe-eyebrow::before { content:''; display:inline-block;",
      "  width:6px; height:6px; border-radius:50%%; background:%2$s;",
      "  vertical-align:middle; margin:-2px 8px 0 0; }",
      "#%1$s .chanwe-title { font: 600 20px/1.1 %7$s;",
      "  letter-spacing:-0.015em; color:%3$s; }",
      "#%1$s .gt_subtitle { font: 400 13px/1.45 %8$s !important;",
      "  color:%4$s; padding-top:4px !important; }",
      # Column labels: mono labels (the one place for spaced capitals) in
      # fg-muted on the tint header, matching chanwe_reactable()
      "#%1$s .gt_col_heading { font: 500 10px/1.2 %6$s !important;",
      "  letter-spacing:.12em; text-transform:uppercase; color:%4$s;",
      "  background:%5$s !important; }",
      # chanwe-brand's generic `thead th { border-bottom: ... !important }`
      # (for plain markdown tables) otherwise wins over column_labels.border
      # .bottom.* above and repaints this ink instead of the hairline
      "#%1$s thead th { border-bottom:1px solid %9$s !important; }",
      # Spanners: the same mono label on the tint, a hairline under the label
      "#%1$s .gt_column_spanner_outer { background:%5$s !important; }",
      "#%1$s .gt_column_spanner { font: 500 10px/1.2 %6$s !important;",
      "  letter-spacing:.12em; text-transform:uppercase; color:%4$s !important;",
      "  border-bottom:1px solid %9$s !important; }",
      "#%1$s .gt_row { font-variant-numeric: tabular-nums; }",
      "#%1$s .gt_row.gt_right { font-family:%6$s; font-size:12px; }",
      "#%1$s .gt_stub { color:%3$s; font-weight:500; }",
      # Source note: the quiet mono label (styled inline, see
      # chanwe_html_stamp_style())
      "#%1$s .gt_sourcenote { line-height:1 !important; }",
      # hairline above the source note, matching the reactable caption
      # (no source_notes.border.top.* in gt::tab_options)
      "#%1$s .gt_sourcenotes td { border-top:1px solid %9$s !important;",
      "  padding:10px 16px 12px !important; }",
      # No zebra striping -- flat rows (transparent over the table
      # background), same n100 hover tint as chanwe_reactable()'s
      # highlightColor. Quarto wraps gt tables in Bootstrap's own
      # .table-striped class (separate from gt's native row.striping option,
      # already off above); Bootstrap paints it with an inset box-shadow,
      # not background-color, so that's what has to be neutralised here.
      # Cells gt::data_color() fills carry an inline background: keep it.
      "#%1$s tbody tr > td:not([style*='background']), #%1$s tbody tr > th",
      "  { background:transparent !important; box-shadow:none !important;",
      "    transition: background-color 120ms ease-out; }",
      "#%1$s tbody tr > td[style*='background'] { box-shadow:none !important; }",
      "#%1$s tbody tr:hover > td:not([style*='background']), #%1$s tbody tr:hover > th",
      "  { background:%5$s !important; }",
      "#%1$s .gt_row, #%1$s .gt_stub { padding-left:16px; padding-right:16px; }",
      "#%1$s .gt_group_heading { padding-left:16px !important; font-weight:500;",
      "  color:%3$s; }",
      "@media (prefers-reduced-motion: reduce) {",
      "  #%1$s tbody tr > td, #%1$s tbody tr > th { transition: none; } }",
      sep = "\n"
    ),
    id, tk$accent, tk$ink, tk$fg_muted, tk$tint,
    .cw_font_mono, .cw_font_display, .cw_font_sans, tk$hairline,
    tk$radius_surface, bg
  )
  g <- gt::opt_css(g, css)

  for (col in signed) {
    if (!col %in% names(data)) {
      stop(sprintf("`signed` column '%s' not found in `data`.", col), call. = FALSE)
    }
    cols <- chanwe_signed_color(data[[col]], tk, smaller_is_better)
    for (colour in unique(cols)) {
      g <- gt::tab_style(
        g,
        style = gt::cell_text(color = colour, weight = 500),
        locations = gt::cells_body(columns = col, rows = which(cols == colour))
      )
    }
  }

  if (!is.null(focus_at)) {
    g <- gt::tab_style(
      g,
      style = list(gt::cell_fill(color = .cw_focus_fill(bg)), gt::cell_text(weight = 700)),
      locations = gt::cells_body(columns = focus)
    )
    # The label's ground is set !important above, so the tab is too.
    g <- gt::tab_style(
      g,
      style = gt::css(
        "background" = paste(tk$ink, "!important"), "color" = paste(.cw_tk("paper"), "!important"),
        "border-radius" = "6px 6px 0 0"
      ),
      locations = gt::cells_column_labels(columns = focus)
    )
  }

  if (!is.null(caption)) {
    g <- gt::tab_source_note(g, gt::html(sprintf(
      "<span class='chanwe-stamp' style='%s'>%s</span>",
      chanwe_html_stamp_style(caption_style), chanwe_html_escape(caption)
    )))
  }
  g
}
