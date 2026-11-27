test_that("S3 methods and offline basd_download safeguards work deterministically", {
  # Construct synthetic basd_catalog object offline
  df_files <- data.frame(
    filename = "gfdl-esm4_r1i1p1f1_ssp370_pr_daily_2015_2020.nc",
    model_slug = "gfdl-esm4",
    member = "r1i1p1f1",
    experiment = "ssp370",
    variable = "pr",
    frequency = "daily",
    start_year = 2015L,
    end_year = 2020L,
    scenario = "ssp370",
    model = "GFDL-ESM4",
    url = "https://example.invalid/gfdl-esm4_r1i1p1f1_ssp370_pr_daily_2015_2020.nc",
    stringsAsFactors = FALSE
  )

  cat_obj <- structure(
    list(
      data = df_files,
      files = df_files,
      scenarios = "ssp370",
      models = "GFDL-ESM4",
      variables = "pr",
      count = 1L,
      total_files = 1L
    ),
    class = "basd_catalog"
  )

  expect_output(print(cat_obj), "BASD-CMIP6-PE Remote Catalog")
  expect_output(summary(cat_obj), "Catalog Matrix Summary")
  expect_equal(nrow(as.data.frame(cat_obj)), 1L)

  # Construct empty basd_plan object offline and test basd_download()
  empty_df <- df_files[0, , drop = FALSE]
  empty_plan <- structure(
    list(
      request = list(location = tempdir(), crop = FALSE, mask_points = FALSE),
      temporal_ranges = list(list(start_year = 2020, end_year = 2025)),
      files = empty_df,
      data = empty_df,
      total_files = 0L,
      estimated_size_bytes = 0,
      estimated_size_formatted = "0.0 MB",
      estimated_time_formatted = "0 sec",
      warnings = "No remote files found matching the requested criteria.",
      spatial_mode = "Inactive",
      spatial_active = FALSE
    ),
    class = "basd_plan"
  )

  expect_output(print(empty_plan), "BASD-CMIP6-PE Download Plan")
  expect_output(summary(empty_plan), "No matching files in plan")
  expect_equal(nrow(as.data.frame(empty_plan)), 0L)

  expect_warning(
    dl_empty <- basd_download(empty_plan),
    "No files to download"
  )
  expect_s3_class(dl_empty, "basd_download")
  expect_equal(dl_empty$total_files, 0L)
  expect_output(print(dl_empty), "BASD-CMIP6-PE Download Result")
  expect_output(summary(dl_empty), "BASD-CMIP6-PE Download Result")

  # Invalid input to basd_download must error cleanly
  expect_error(basd_download(list(a = 1)), "valid S3 object of class 'basd_plan'")
})

test_that("Live PIK Potsdam catalog and basd_plan work when server is reachable", {
  skip_on_cran()

  probe <- tryCatch(
    httr::HEAD(basd_get_config("base_url"), httr::timeout(10)),
    error = function(e) NULL
  )
  if (is.null(probe) || httr::status_code(probe) != 200) {
    skip("PIK Potsdam server is currently unreachable.")
  }

  estaciones <- data.frame(
    estacion = c("Piura", "Lima", "Cusco"),
    lon      = c(-80.63, -77.04, -71.96),
    lat      = c(-5.19,  -12.04, -13.53)
  )

  plan <- suppressMessages(basd_plan(
    location    = tempdir(),
    scenarios   = "ssp370",
    models      = "GFDL-ESM4",
    variables   = c("pr", "tas"),
    point       = estaciones,
    period      = c(2020, 2025),
    mask_points = TRUE
  ))

  expect_s3_class(plan, "basd_plan")
  expect_true(plan$total_files >= 2)
  expect_true(plan$spatial_active)
  expect_match(plan$spatial_mode, "Multiple Points \\(3 point\\(s\\)\\).*\\[Masked: NA\\]")

  # Verify in-memory sf object support in basd_plan without basename() error
  shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")
  sf_piura <- sf::st_read(shp_piura, quiet = TRUE)
  plan_sf <- suppressMessages(basd_plan(
    location    = tempdir(),
    scenarios   = "ssp370",
    models      = "GFDL-ESM4",
    variables   = "pr",
    vector_file = sf_piura,
    period      = c(2020, 2025)
  ))
  expect_s3_class(plan_sf, "basd_plan")
  expect_match(plan_sf$spatial_mode, "<sf object>")
})
