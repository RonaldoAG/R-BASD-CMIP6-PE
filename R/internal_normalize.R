# CF-1.7 Output Normalization Functions

#' Normalize a SpatRaster to CF-1.7 Standards
#'
#' Prepares a \code{SpatRaster} for NetCDF export by clearing inherited GDAL
#' domain tags with platform-dependent encodings, assigning UDUNITS-2 ASCII
#' units and CF long names, and validating spatial and temporal metadata.
#'
#' @param r   A \code{SpatRaster} to normalize.
#' @param var Character. Variable key in the CF registry
#'            (\code{"pr"}, \code{"tas"}, \code{"tasmax"}, or \code{"tasmin"}).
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

  # Clear inherited GDAL domain metadata tags that may contain non-UTF-8 bytes
  tryCatch(
    terra::metags(r) <- NULL,
    error = function(e) NULL
  )

  # Assign UDUNITS-2 ASCII units ("mm" or "degC")
  tryCatch(
    terra::units(r) <- cf$units,
    error = function(e) NULL
  )

  # Assign CF long_name description
  tryCatch(
    terra::longnames(r) <- cf$long_name,
    error = function(e) NULL
  )

  basd_cf_validate(r, var, cf)

  r
}

#' Internal Validation Gate Before NetCDF Writing
#'
#' Verifies CRS definition, unit consistency, time axis presence, layer count,
#' and ASCII unit encoding on a normalized \code{SpatRaster}, emitting warnings
#' without interrupting execution.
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
#' CF global attributes registry, appending an ISO 8601 provenance entry in \code{history}.
#'
#' @param var          Character. Variable name (e.g. \code{"tas"}).
#' @param spatial_desc Character. Description of the spatial subset.
#'
#' @return A character vector of \code{"key=value"} pairs for \code{terra::writeCDF(atts = ...)}.
#'
#' @keywords internal
basd_cf_global_atts <- function(var = "", spatial_desc = "") {
  global <- basd_get_config("cf_global_attrs")

  history_entry <- sprintf(
    "%s: Spatial subset (%s) and CF-1.7 standardization by basdcmip6pe v0.2.0 (variable: %s)",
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
#' Writes variable-level CF attributes (\code{standard_name}, \code{long_name},
#' \code{cell_methods}) directly via \code{ncdf4::ncatt_put}.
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
