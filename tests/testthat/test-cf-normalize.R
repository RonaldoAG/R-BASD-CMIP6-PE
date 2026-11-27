test_that("CF-1.7 normalization engine strips corrupt metadata and writes compliant NetCDF", {
  # Build synthetic daily temperature SpatRaster over Peru-Ecuador subset
  r <- terra::rast(
    ncols = 10, nrows = 10,
    xmin = -81.0, xmax = -80.0,
    ymin = -6.0, ymax = -5.0,
    nlyrs = 3,
    crs = "EPSG:4326"
  )
  terra::values(r) <- runif(300, min = 18, max = 30)
  terra::time(r) <- as.Date("2020-01-01") + 0:2

  # Inject simulated non-UTF8 / provider metag
  terra::metags(r) <- c("provider_tag=corrupt_encoding")

  r_norm <- basd_cf_normalize(r, "tas")
  expect_equal(unique(terra::units(r_norm)), "degC")
  expect_equal(unique(terra::longnames(r_norm)), "Near-Surface Air Temperature")

  # Write synthetic raw NetCDF and test standalone basd_crop() with point & polygon
  raw_nc <- file.path(tempdir(), "gfdl-esm4_r1i1p1f1_ssp370_tas_daily_2020_2020.nc")
  on.exit(unlink(raw_nc), add = TRUE)
  terra::writeCDF(r, filename = raw_nc, varname = "tas", overwrite = TRUE)

  # 1. Single point crop via basd_crop()
  out_pt <- file.path(tempdir(), "test_crop_pt_tas.nc")
  on.exit(unlink(out_pt), add = TRUE)
  res_pt <- suppressMessages(basd_crop(
    ncdf_file = raw_nc,
    lon = -80.55,
    lat = -5.45,
    output_file = out_pt,
    overwrite = TRUE
  ))
  expect_equal(res_pt, out_pt)
  expect_true(file.exists(out_pt))

  # Verify CF-1.7 attributes via ncdf4
  nc <- ncdf4::nc_open(out_pt)
  expect_equal(ncdf4::ncatt_get(nc, 0, "Conventions")$value, "CF-1.7")
  expect_equal(ncdf4::ncatt_get(nc, "tas", "units")$value, "degC")
  expect_equal(ncdf4::ncatt_get(nc, "tas", "standard_name")$value, "air_temperature")
  expect_equal(ncdf4::ncatt_get(nc, "tas", "cell_methods")$value, "time: mean")
  ncdf4::nc_close(nc)

  # 2. Multi-point crop with mask_points = TRUE
  pts <- data.frame(lon = c(-80.85, -80.15), lat = c(-5.85, -5.15))
  out_multi <- file.path(tempdir(), "test_crop_multi_tas.nc")
  on.exit(unlink(out_multi), add = TRUE)
  res_multi <- suppressMessages(basd_crop(
    ncdf_file = raw_nc,
    point = pts,
    output_file = out_multi,
    overwrite = TRUE,
    mask_points = TRUE
  ))
  r_multi <- terra::rast(res_multi)
  # Intermediate non-station cells must be masked to NA
  expect_true(any(is.na(terra::values(r_multi[[1]]))))

  # 3. Bundled sample_piura_pr.nc crop and variable name inference
  sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
  out_sample <- file.path(tempdir(), "test_sample_pr_crop.nc")
  on.exit(unlink(out_sample), add = TRUE)
  res_sample <- suppressMessages(basd_crop(
    ncdf_file = sample_nc,
    lon = -80.63,
    lat = -5.19,
    output_file = out_sample,
    overwrite = TRUE
  ))
  nc_pr <- ncdf4::nc_open(res_sample)
  expect_equal(ncdf4::ncatt_get(nc_pr, "pr", "units")$value, "mm")
  expect_equal(ncdf4::ncatt_get(nc_pr, "pr", "standard_name")$value, "lwe_thickness_of_precipitation_amount")
  ncdf4::nc_close(nc_pr)
})
