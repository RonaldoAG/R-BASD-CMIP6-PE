test_that("basd_validate_inputs enforces strict input validation and auto-detects crop", {
  # Invalid variable
  expect_error(
    basd_validate_inputs(variables = "wind"),
    "Invalid variable"
  )

  # Unpaired lon or lat
  expect_error(
    basd_validate_inputs(lon = -80.63),
    "Both 'lon' and 'lat' must be provided together"
  )
  expect_error(
    basd_validate_inputs(lat = -5.19),
    "Both 'lon' and 'lat' must be provided together"
  )

  # Invalid crop / mask_points
  expect_error(
    basd_validate_inputs(crop = "yes"),
    "Parameter 'crop' must be a single logical"
  )
  expect_error(
    basd_validate_inputs(mask_points = NA),
    "Parameter 'mask_points' must be a single logical"
  )

  # Auto-detection of crop when spatial arguments are supplied vs omitted
  v_none <- basd_validate_inputs(location = tempdir(), variables = "pr")
  expect_false(v_none$crop)

  v_pt <- basd_validate_inputs(location = tempdir(), lon = -80.63, lat = -5.19)
  expect_true(v_pt$crop)

  v_override <- basd_validate_inputs(location = tempdir(), lon = -80.63, lat = -5.19, crop = FALSE)
  expect_false(v_override$crop)
})
