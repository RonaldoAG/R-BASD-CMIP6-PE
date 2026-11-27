# Output Standardization: CF-Conventions Output Normalization Engine
# basd_cf_normalize() converts a SpatRaster from any source into a CF-1.7
# compliant object, ready for terra::writeCDF().

#' Normalize a SpatRaster to CF-1.7 Standards
#'
#' Applies a complete CF-1.7 output standardization to a SpatRaster before
#' writing to NetCDF:
#' \enumerate{
#'   \item Clears all inherited provider metadata (GDAL domain tags / metags)
#'         that may contain non-portable encodings (e.g. Latin-1 degree symbol)
#'   \item Applies verified CF standard_name, long_name, and UDUNITS-2 units
#'         from the package's internal CF registry
#'   \item Validates that the result is ready for cross-platform NetCDF writing
#' }
#'
#' @param r   A \code{SpatRaster} to normalize.
#' @param var Character. Variable name key in the CF registry
#'            (one of \code{"pr"}, \code{"tas"}, \code{"tasmax"}, \code{"tasmin"}).
#' @return    The normalized \code{SpatRaster}, ready for \code{terra::writeCDF()}.
#'
#' @keywords internal
basd_cf_normalize <- function(r, var) {
  cf <- basd_get_config("cf_metadata")[[var]]

  if (is.null(cf)) {
    basd_log(
      "WARN",
      "Variable '%s' not found in CF registry. Output will not be normalized.",
      var
    )
    return(r)
  }

  # Step 1 — Clear all inherited GDAL-domain metadata tags.
  tryCatch(
    terra::metags(r) <- NULL,
    error = function(e) NULL
  )

  # Step 2 — Apply CF-verified, pure-ASCII units (UDUNITS-2 compliant).
  tryCatch(
    terra::units(r) <- cf$units,
    error = function(e) NULL
  )

  # Step 3 — Apply CF long_name (human-readable description).
  tryCatch(
    terra::longnames(r) <- cf$long_name,
    error = function(e) NULL
  )

  # Step 4 — Internal validation: check the result is safe for writing.
  basd_cf_validate(r, var, cf)

  r
}

#' Internal Validation Gate Before NetCDF Writing
#'
#' Checks that a normalized SpatRaster meets the minimum conditions for
#' producing a valid CF-1.7 NetCDF file. Logs warnings for any violations
#' without halting execution.
#'
#' @param r   A normalized \code{SpatRaster}.
#' @param var Character. Variable name.
#' @param cf  List. CF registry entry for this variable.
#' @return    Invisibly returns \code{TRUE}.
#'
#' @keywords internal
basd_cf_validate <- function(r, var, cf) {
  if (is.na(terra::crs(r)) || terra::crs(r) == "") {
    basd_log(
      "WARN",
      "[CF-VALIDATE] CRS is missing on '%s' output. NetCDF may not be georeferenced.",
      var
    )
  }

  u <- unique(terra::units(r))
  u <- u[nzchar(u)]
  if (length(u) == 0) {
    basd_log(
      "WARN",
      "[CF-VALIDATE] Units attribute is empty for variable '%s'.",
      var
    )
  } else if (!identical(u[1], cf$units)) {
    basd_log(
      "WARN",
      "[CF-VALIDATE] Units mismatch: expected '%s', found '%s'. Check normalization.",
      cf$units,
      u[1]
    )
  }

  if (!terra::has.time(r)) {
    basd_log(
      "WARN",
      "[CF-VALIDATE] No time dimension found in '%s' output. CF temporal axis may be absent.",
      var
    )
  }

  if (terra::nlyr(r) == 0) {
    basd_log(
      "WARN",
      "[CF-VALIDATE] Output SpatRaster for '%s' has 0 layers. File will be empty.",
      var
    )
  }

  all_units <- terra::units(r)
  non_ascii <- any(vapply(all_units, function(x) {
    tryCatch(
      nchar(x, type = "bytes") != nchar(x, type = "chars"),
      error = function(e) TRUE
    )
  }, logical(1)), na.rm = TRUE)

  if (non_ascii) {
    basd_log(
      "WARN",
      "[CF-VALIDATE] Non-ASCII bytes detected in units of '%s'. writeCDF may fail on R >= 4.2.",
      var
    )
  }

  invisible(TRUE)
}

#' Build CF Global Attributes Vector for terra::writeCDF()
#'
#' Constructs the \code{atts} argument for \code{terra::writeCDF()} from the package's
#' CF global attributes registry, adding a dynamic ISO 8601 history entry.
#'
#' @param var          Character. Variable name (e.g. \code{"tas"}).
#' @param spatial_desc Character. Human-readable description of the spatial subset.
#'
#' @return A character vector of \code{"key=value"} pairs for \code{terra::writeCDF(atts = ...)}.
#'
#' @keywords internal
basd_cf_global_atts <- function(var = "", spatial_desc = "") {
  global <- basd_get_config("cf_global_attrs")

  history_entry <- sprintf(
    "%s: Spatial subset (%s) and CF-1.7 output standardization by basdcmip6pe v0.2.0 (variable: %s)",
    format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    if (nzchar(spatial_desc)) spatial_desc else "spatial subset",
    if (nzchar(var)) var else "unknown"
  )
  global$history <- history_entry

  nms <- names(global)
  vals <- vapply(global, function(v) gsub("=", ":", as.character(v)), character(1))
  paste0(nms, "=", vals)
}

#' Post-Process NetCDF File to Inject CF Variable Attributes
#'
#' Opens the written NetCDF file and writes variable-level CF attributes
#' (\code{standard_name}, \code{long_name}, \code{cell_methods}) directly
#' via \code{ncdf4::ncatt_put}.
#'
#' @param output_path Path to the NetCDF file created by \code{terra::writeCDF()}.
#' @param var         Variable name (e.g. \code{"tas"}, \code{"pr"}).
#'
#' @return Logical. \code{TRUE} on success, \code{FALSE} otherwise.
#' @keywords internal
basd_cf_post_write_atts <- function(output_path, var) {
  cf <- basd_get_config("cf_metadata")[[var]]
  if (is.null(cf) || !file.exists(output_path)) return(FALSE)

  tryCatch({
    nc <- ncdf4::nc_open(output_path, write = TRUE)
    on.exit(ncdf4::nc_close(nc), add = TRUE)

    if (var %in% names(nc$var)) {
      if (!is.null(cf$standard_name)) {
        ncdf4::ncatt_put(nc, var, "standard_name", cf$standard_name)
      }
      if (!is.null(cf$long_name)) {
        ncdf4::ncatt_put(nc, var, "long_name", cf$long_name)
      }
      if (!is.null(cf$cell_methods)) {
        ncdf4::ncatt_put(nc, var, "cell_methods", cf$cell_methods)
      }
    }
    TRUE
  }, error = function(e) {
    basd_log("WARN", "Failed to write CF variable attributes post-export: %s", e$message)
    FALSE
  })
}
