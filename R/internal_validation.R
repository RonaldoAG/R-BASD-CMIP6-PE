# Exhaustive Centralized Validation Engine

# Validate Input Parameters for Catalog, Planning, and Download Operations
basd_validate_inputs <- function(location = NULL,
                                 models = NULL,
                                 scenarios = NULL,
                                 variables = NULL,
                                 year = NULL,
                                 period = NULL,
                                 periods = NULL,
                                 vector_file = NULL,
                                 point = NULL,
                                 lon = NULL,
                                 lat = NULL,
                                 crop = NULL,
                                 mask_points = FALSE) {

  if (!is.null(location)) {
    if (!is.character(location) || length(location) != 1 || !nzchar(location)) {
      basd_log("ERROR", "Parameter 'location' must be a single non-empty string directory path.")
    }
    if (!dir.exists(location)) {
      tryCatch({
        dir.create(location, recursive = TRUE)
      }, error = function(e) {
        basd_log("ERROR", "Cannot create destination directory '%s': %s", location, e$message)
      })
    }
    location <- normalizePath(location, winslash = "/", mustWork = FALSE)
  }

  supported_vars <- basd_get_config("supported_variables")
  if (is.null(variables) || identical(variables, "all")) {
    variables <- supported_vars
  } else {
    if (!is.character(variables) || length(variables) == 0) {
      basd_log("ERROR", "Parameter 'variables' must be a character vector of supported variable names.")
    }
    invalid_vars <- setdiff(variables, supported_vars)
    if (length(invalid_vars) > 0) {
      basd_log(
        "ERROR",
        "Invalid variable(s): %s. Supported variables are: %s",
        paste(invalid_vars, collapse = ", "),
        paste(supported_vars, collapse = ", ")
      )
    }
  }

  if (!is.null(year) && (!is.numeric(year) || length(year) == 0 || any(is.na(year)))) {
    basd_log("ERROR", "Parameter 'year' must be a non-missing numeric year (e.g. 2030).")
  }
  if (!is.null(period) && (!is.numeric(period) || length(period) == 0 || any(is.na(period)))) {
    basd_log("ERROR", "Parameter 'period' must be a non-missing numeric vector (e.g. c(2020, 2050)).")
  }
  if (!is.null(periods) && (!is.list(periods) || length(periods) == 0)) {
    basd_log("ERROR", "Parameter 'periods' must be a non-empty list of numeric vectors, e.g. list(c(1981, 2010), c(2021, 2050)).")
  }

  if (xor(is.null(lon), is.null(lat))) {
    basd_log("ERROR", "Both 'lon' and 'lat' must be provided together when specifying point coordinates.")
  }
  if (!is.null(lon) && (!is.numeric(lon) || length(lon) != 1 || is.na(lon))) {
    basd_log("ERROR", "Parameter 'lon' must be a single numeric longitude (e.g. -80.63). For multiple points, use 'point = data.frame(lon = ..., lat = ...)'.")
  }
  if (!is.null(lat) && (!is.numeric(lat) || length(lat) != 1 || is.na(lat))) {
    basd_log("ERROR", "Parameter 'lat' must be a single numeric latitude (e.g. -5.19). For multiple points, use 'point = data.frame(lon = ..., lat = ...)'.")
  }

  has_spatial <- !is.null(vector_file) || !is.null(point) || (!is.null(lon) && !is.null(lat))
  if (is.null(crop)) {
    crop <- has_spatial
  } else {
    if (!is.logical(crop) || length(crop) != 1 || is.na(crop)) {
      basd_log("ERROR", "Parameter 'crop' must be a single logical value (TRUE/FALSE).")
    }
  }

  if (!is.logical(mask_points) || length(mask_points) != 1 || is.na(mask_points)) {
    basd_log("ERROR", "Parameter 'mask_points' must be a single logical value (TRUE/FALSE).")
  }

  list(
    location = location,
    models = models,
    scenarios = scenarios,
    variables = variables,
    year = year,
    period = period,
    periods = periods,
    vector_file = vector_file,
    point = point,
    lon = lon,
    lat = lat,
    crop = crop,
    mask_points = mask_points
  )
}
