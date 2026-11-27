test_that("Temporal planning engine resolves correct files for year, period, and periods list", {
  df_cat <- data.frame(
    filename = c(
      "gfdl-esm4_r1i1p1f1_historical_pr_daily_1981_1990.nc",
      "gfdl-esm4_r1i1p1f1_historical_pr_daily_1991_2000.nc",
      "gfdl-esm4_r1i1p1f1_historical_pr_daily_2001_2010.nc",
      "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2015_2020.nc",
      "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2021_2030.nc",
      "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2031_2040.nc",
      "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2041_2050.nc"
    ),
    start_year = c(1981L, 1991L, 2001L, 2015L, 2021L, 2031L, 2041L),
    end_year   = c(1990L, 2000L, 2010L, 2020L, 2030L, 2040L, 2050L),
    stringsAsFactors = FALSE
  )

  # Single year
  res_year <- suppressMessages(basd_resolve_temporal_plan(df_cat, year = 2030))
  expect_equal(nrow(res_year), 1)
  expect_equal(res_year$start_year, 2021L)

  # Single period
  res_period <- suppressMessages(basd_resolve_temporal_plan(df_cat, period = c(2020, 2045)))
  expect_equal(nrow(res_period), 4)
  expect_equal(res_period$start_year, c(2015L, 2021L, 2031L, 2041L))

  # Multiple periods (baseline 1981-2010 and future 2021-2050)
  res_periods <- suppressMessages(
    basd_resolve_temporal_plan(df_cat, periods = list(c(1981, 2010), c(2021, 2050)))
  )
  expect_equal(nrow(res_periods), 6)
  expect_equal(res_periods$start_year, c(1981L, 1991L, 2001L, 2021L, 2031L, 2041L))

  # Out-of-range year triggers warning and returns 0 rows
  expect_warning(
    res_empty <- basd_resolve_temporal_plan(df_cat, year = 2200),
    "No remote files cover"
  )
  expect_equal(nrow(res_empty), 0)
})
