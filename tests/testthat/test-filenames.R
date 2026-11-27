test_that("CMIP6 filename parser extracts correct metadata fields", {
  fname <- "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2021_2030.nc"
  meta <- basd_parse_filename(fname)

  expect_type(meta, "list")
  expect_equal(meta$filename, fname)
  expect_equal(meta$model_slug, "gfdl-esm4")
  expect_equal(meta$member, "r1i1p1f1")
  expect_equal(meta$experiment, "ssp126")
  expect_equal(meta$variable, "pr")
  expect_equal(meta$frequency, "daily")
  expect_equal(meta$start_year, 2021L)
  expect_equal(meta$end_year, 2030L)
})

test_that("Filename parser handles invalid or malformed filenames gracefully", {
  expect_null(basd_parse_filename("invalid_filename.nc"))
  expect_null(basd_parse_filename(""))
  expect_null(basd_parse_filename(NULL))
  expect_null(basd_parse_filename("a_b_c_pr_daily_notyear_2030.nc"))
})
