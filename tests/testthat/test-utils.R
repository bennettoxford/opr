test_that("filter_like_or_in builds an IN filter for exact values", {
  lf <- dbplyr::lazy_frame(practice = character(), con = dbplyr::simulate_dbi())
  sql <- filter_like_or_in(
    lf,
    dbplyr::simulate_dbi(),
    "practice",
    c("P1", "P2")
  ) |>
    dbplyr::sql_render() |>
    as.character()
  expect_match(sql, "IN \\('P1', 'P2'\\)")
})

test_that("filter_like_or_in works on a column other than bnf_code", {
  con <- local_test_con()
  query <- dplyr::tbl(con, "normalised_prescribing")

  # Exact match
  df <- filter_like_or_in(query, con, "practice", c("P2", "P3")) |>
    dplyr::collect()
  expect_equal(nrow(df), 3)
  expect_setequal(df$practice, c("P2", "P3"))

  # Wildcard match
  df <- filter_like_or_in(query, con, "practice", "P1%") |>
    dplyr::collect()
  expect_equal(nrow(df), 2)
  expect_true(all(df$practice == "P1"))
})

test_that("check_date passes NULL through", {
  expect_null(check_date(NULL))
})

test_that("check_date accepts dates and date strings", {
  expect_equal(check_date("2023-01-01"), as.Date("2023-01-01"))
  expect_equal(check_date(as.Date("2023-01-01")), as.Date("2023-01-01"))
})

test_that("check_date rejects invalid input", {
  expect_error(check_date("not-a-date"), "must be a single date")
  expect_error(
    check_date(c("2023-01-01", "2023-02-01")),
    "must be a single date"
  )
  expect_error(check_date(NA), "must be a single date")
})
