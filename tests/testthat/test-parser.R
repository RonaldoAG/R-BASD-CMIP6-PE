test_that("Generic HTML index parser extracts directory links and NetCDF files", {
  sample_html <- '<html><body>
  <a href="?C=N;O=D">Name</a>
  <a href="/data/doi/">Root Parent</a>
  <a href="../">Parent Directory</a>
  <a href="historical/">historical/</a>
  <a href="ssp126/">ssp126/</a>
  <a href="gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2021_2030.nc">gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2021_2030.nc</a>
  </body></html>'

  parsed <- basd_parse_html_index(sample_html, "https://example.com/")
  expect_equal(parsed$dirs, c("historical", "ssp126"))
  expect_equal(parsed$files, "gfdl-esm4_r1i1p1f1_ssp126_pr_daily_2021_2030.nc")
})

test_that("HTML parser handles NULL input safely", {
  parsed <- basd_parse_html_index(NULL, "https://example.com/")
  expect_equal(parsed$dirs, character(0))
  expect_equal(parsed$files, character(0))
})
