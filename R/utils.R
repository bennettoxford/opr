# Add a label column to a lazy query from a lookup tibble, e.g., setting ->
# setting_label. Builds a case_when() so the labelling happens in SQL and
# works on read-only connections (a join with copy = TRUE would need
# permission to create temporary tables).
add_lookup_label <- function(query, lookup, code_col, label_col) {
  code_sym <- rlang::sym(code_col)
  cases <- lapply(seq_len(nrow(lookup)), function(i) {
    rlang::expr(
      !!code_sym == !!lookup[[code_col]][[i]] ~ !!lookup[[label_col]][[i]]
    )
  })
  dplyr::mutate(
    query,
    !!rlang::sym(label_col) := dplyr::case_when(!!!cases)
  )
}

# Filter query by a column against a vector of values, some of which may be
# "%" wildcard patterns. If any value contains "%", all values are matched
# with SQL LIKE (an exact value like "300" behaves the same under LIKE as
# under ==); otherwise a plain %in% filter is used. Values are quoted with
# DBI so they can't be used to inject SQL.
filter_like_or_in <- function(query, con, column, values) {
  if (any(grepl("%", values, fixed = TRUE))) {
    like_sql <- paste0(
      column,
      " LIKE ",
      DBI::dbQuoteString(con, values),
      collapse = " OR "
    )
    dplyr::filter(query, dbplyr::sql(like_sql))
  } else {
    dplyr::filter(query, .data[[column]] %in% !!values)
  }
}

# Validate a single date argument, accepting Date or "YYYY-MM-DD" strings.
# Returns NULL unchanged so optional filters can be skipped.
check_date <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (is.null(x)) {
    return(NULL)
  }
  date <- tryCatch(as.Date(x), error = function(e) as.Date(NA))
  if (length(date) != 1 || is.na(date)) {
    cli::cli_abort(
      "{.arg {arg}} must be a single date or {.val YYYY-MM-DD} string, not {.val {x}}.",
      call = call
    )
  }
  date
}
