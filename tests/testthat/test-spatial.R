test_that("basd_read_vector reads sf, SpatVector, bundled shapefile, and reprojects UTM", {
  # Synthetic polygon in WGS84
  poly <- sf::st_polygon(list(matrix(
    c(-77, -12, -76, -12, -76, -11, -77, -11, -77, -12),
    ncol = 2, byrow = TRUE
  )))
  sf_obj <- sf::st_sf(id = 1, geometry = sf::st_sfc(poly, crs = 4326))

  sp_vec <- basd_read_vector(sf_obj)
  expect_s4_class(sp_vec, "SpatVector")
  expect_equal(terra::crs(sp_vec, describe = TRUE)$code, "4326")

  # Reprojection from UTM Zone 17S (EPSG:32717) to EPSG:4326
  sf_utm <- sf::st_transform(sf_obj, 32717)
  sp_reproj <- basd_read_vector(sf_utm)
  expect_equal(terra::crs(sp_reproj, describe = TRUE)$code, "4326")

  # Bundled Piura basin shapefile in inst/extdata/shp
  shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")
  expect_true(nzchar(shp_piura) && file.exists(shp_piura))
  sp_piura <- basd_read_vector(shp_piura)
  expect_s4_class(sp_piura, "SpatVector")
  expect_equal(terra::geomtype(sp_piura), "polygons")
})

test_that("basd_read_vector supports single point, data.frame, matrix, and list of points", {
  sp_pt1 <- suppressMessages(basd_read_vector(lon = -80.63, lat = -5.19))
  expect_s4_class(sp_pt1, "SpatVector")
  expect_equal(terra::geomtype(sp_pt1), "points")
  expect_equal(nrow(sp_pt1), 1)

  sp_pt2 <- suppressMessages(basd_read_vector(point = c(-77.04, -12.04)))
  expect_s4_class(sp_pt2, "SpatVector")
  expect_equal(nrow(sp_pt2), 1)

  pts_df <- data.frame(
    estacion = c("Piura", "Lima"),
    lon = c(-80.63, -77.04),
    lat = c(-5.19, -12.04)
  )
  sp_pts <- basd_read_vector(point = pts_df)
  expect_equal(nrow(sp_pts), 2)

  pts_list <- list(c(-80.63, -5.19), c(-77.04, -12.04))
  sp_list <- basd_read_vector(point = pts_list)
  expect_equal(nrow(sp_list), 2)

  # Out-of-domain coordinate triggers warning
  expect_warning(
    basd_read_vector(lon = -10, lat = 45),
    "outside the BASD-CMIP6-PE domain"
  )
})
