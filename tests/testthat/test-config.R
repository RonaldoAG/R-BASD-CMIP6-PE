test_that("Configuration environment returns expected defaults and CF-1.7 registry", {
  config <- basd_get_config()
  expect_type(config, "list")
  expect_true("base_url" %in% names(config))
  expect_equal(config$default_crs, "EPSG:4326")
  expect_equal(config$supported_variables, c("pr", "tas", "tasmax", "tasmin"))

  # Domain bounds check
  expect_equal(config$domain$xmin, -82.0)
  expect_equal(config$domain$xmax, -67.0)
  expect_equal(config$domain$ymin, -19.0)
  expect_equal(config$domain$ymax, 2.0)

  # CF metadata registry check
  expect_equal(config$cf_metadata$pr$units, "mm")
  expect_equal(config$cf_metadata$tas$units, "degC")
  expect_equal(config$cf_global_attrs$Conventions, "CF-1.7")

  # Missing key returns NULL safely
  expect_null(basd_get_config("nonexistent_key_xyz"))

  # Getter/setter round-trip
  old_lvl <- basd_get_config("log_level")
  on.exit(basd_set_config("log_level", old_lvl), add = TRUE)
  basd_set_config("log_level", "WARN")
  expect_equal(basd_get_config("log_level"), "WARN")
})
