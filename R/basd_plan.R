#' Generate a Download Execution Plan (basd_plan)
#'
#' Decouples planning from execution by building a detailed download plan object (\code{basd_plan})
#' without transferring any files. Resolves matching catalog files, calculates total estimated size,
#' download time, spatial subsetting configuration, and warnings.
#'
#' @param location Destination directory path. Defaults to \code{getwd()}.
#' @param models Character vector of GCM models or \code{NULL}/\code{"all"}.
#' @param scenarios Character vector of emission scenarios or \code{NULL}/\code{"all"}.
#' @param variables Character vector of climate variables or \code{NULL}/\code{"all"}.
#' @param year Numeric scalar year (e.g. \code{2030}) or \code{NULL}.
#' @param period Numeric vector of start and end years (e.g. \code{c(2020, 2050)}) or \code{NULL}.
#' @param periods List of numeric period vectors (e.g. \code{list(c(1981, 2010), c(2021, 2050))}) or \code{NULL}.
#' @param vector_file File path to a Shapefile (\code{.shp}) or GeoPackage (\code{.gpkg}), or an in-memory spatial object (\code{sf}, \code{sfc}, \code{SpatVector}).
#' @param point Spatial point coordinate(s) in WGS84 (\code{EPSG:4326}): either a length-2 numeric vector \code{c(lon, lat)}, a \code{data.frame} or \code{matrix} with longitude/latitude columns, or a \code{list} of coordinate pairs.
#' @param lon Numeric scalar longitude coordinate in WGS84 (e.g. \code{-80.63}). Must be paired with \code{lat}.
#' @param lat Numeric scalar latitude coordinate in WGS84 (e.g. \code{-5.19}). Must be paired with \code{lon}.
#' @param crop Logical. Whether spatial cropping is requested. Defaults automatically to \code{TRUE} when spatial inputs are supplied, or \code{FALSE} otherwise.
#' @param mask_points Logical. When multiple points are provided via \code{point}, whether to mask intermediate grid cells outside the points to \code{NA}. Defaults to \code{FALSE}.
#' @return An S3 object of class \code{basd_plan}.
#' @export
#' @examples
#' \donttest{
#' if (interactive()) {
#'   plan <- basd_plan(
#'     scenarios = c("historical", "ssp370"),
#'     models = c("GFDL-ESM4", "MPI-ESM1-2-HR"),
#'     variables = c("pr", "tas"),
#'     lon = -80.63,
#'     lat = -5.19,
#'     period = c(2020, 2050),
#'     location = tempdir()
#'   )
#'   print(plan)
#'   summary(plan)
#' }
#' }
basd_plan <- function(location = getwd(),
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

  params <- basd_validate_inputs(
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

  cat_obj <- basd_catalog(
    models = params$models,
    scenarios = params$scenarios,
    variables = params$variables,
    year = params$year,
    period = params$period,
    periods = params$periods
  )

  df_files <- cat_obj$data
  n_files <- nrow(df_files)

  warnings_list <- character(0)
  temp_ranges <- basd_normalize_temporal_range(
    year = params$year,
    period = params$period,
    periods = params$periods
  )

  if (n_files == 0) {
    warnings_list <- c(warnings_list, "No remote files found matching the requested criteria.")
    total_bytes <- 0
  } else {
    total_bytes <- n_files * 220 * 1024 * 1024
  }

  size_mb <- total_bytes / (1024 * 1024)
  size_formatted <- if (size_mb >= 1024) {
    sprintf("%.2f GB", size_mb / 1024)
  } else {
    sprintf("%.1f MB", size_mb)
  }

  est_time_sec <- round(size_mb / 5)
  est_time_str <- if (est_time_sec >= 60) {
    sprintf("%.1f min", est_time_sec / 60)
  } else {
    sprintf("%d sec", est_time_sec)
  }

  has_point <- !is.null(params$point) || (!is.null(params$lon) && !is.null(params$lat))
  has_vector <- !is.null(params$vector_file)

  spatial_active <- (has_point || has_vector) && params$crop

  spatial_mode <- if (spatial_active) {
    mask_str <- if (isTRUE(params$mask_points)) " [Masked: NA]" else ""
    if (!is.null(params$lon) && !is.null(params$lat)) {
      sprintf("Point Coordinate [Lon: %.2f, Lat: %.2f] (EPSG:4326)", params$lon, params$lat)
    } else if (!is.null(params$point)) {
      if (is.matrix(params$point) || is.data.frame(params$point)) {
        sprintf("Multiple Points (%d point(s)) (EPSG:4326)%s", nrow(params$point), mask_str)
      } else if (is.list(params$point)) {
        sprintf("Multiple Points (%d point(s)) (EPSG:4326)%s", length(params$point), mask_str)
      } else if (is.numeric(params$point) && length(params$point) == 2) {
        sprintf("Point Coordinate [Lon: %.2f, Lat: %.2f] (EPSG:4326)", params$point[1], params$point[2])
      } else {
        sprintf("Custom Spatial Point Target (EPSG:4326)%s", mask_str)
      }
    } else if (has_vector) {
      vec_label <- if (is.character(params$vector_file)) {
        basename(params$vector_file)
      } else {
        sprintf("<%s object>", class(params$vector_file)[1])
      }
      sprintf("Vector Boundary (%s)", vec_label)
    } else {
      "Spatial Target Active"
    }
  } else {
    "Inactive (Full Peru-Ecuador Domain 19S-2N, 82W-67W)"
  }

  plan <- list(
    request = params,
    temporal_ranges = temp_ranges,
    files = df_files,
    data = df_files,
    total_files = n_files,
    estimated_size_bytes = total_bytes,
    estimated_size_formatted = size_formatted,
    estimated_time_formatted = est_time_str,
    warnings = warnings_list,
    spatial_mode = spatial_mode,
    spatial_active = spatial_active
  )
  class(plan) <- "basd_plan"
  plan
}

#' Print S3 Method for basd_plan
#' @param x Object of class \code{basd_plan}.
#' @param ... Additional arguments (unused).
#' @return Invisibly returns \code{x}.
#' @export
print.basd_plan <- function(x, ...) {
  cat("===========================================\n")
  cat("         BASD-CMIP6-PE Download Plan        \n")
  cat("===========================================\n")

  scen_vec <- unique(x$files$scenario)
  mod_vec <- unique(x$files$model)
  var_vec <- unique(x$files$variable)

  temp_str <- if (!is.null(x$temporal_ranges) && length(x$temporal_ranges) > 0) {
    p_strs <- vapply(
      x$temporal_ranges,
      function(pr) sprintf("%d-%d", pr$start_year, pr$end_year),
      character(1)
    )
    paste(p_strs, collapse = "; ")
  } else {
    "Full Available Timeline"
  }

  cat(sprintf("Models           : %s\n", .format_summary_list(mod_vec)))
  cat(sprintf("Scenarios        : %s\n", .format_summary_list(scen_vec)))
  cat(sprintf("Variables        : %s\n", .format_summary_list(var_vec)))
  cat(sprintf("Periods          : %s\n", temp_str))
  cat(sprintf("Destination      : %s\n", x$request$location))
  cat(sprintf("Spatial Target   : %s\n", x$spatial_mode))
  cat("-------------------------------------------\n")
  cat(sprintf("Target Files     : %d\n", x$total_files))
  cat(sprintf("Estimated Size   : %s\n", x$estimated_size_formatted))
  cat(sprintf("Estimated Time   : %s\n", x$estimated_time_formatted))

  if (length(x$warnings) > 0) {
    cat("\n[!] Warnings:\n")
    for (w in x$warnings) cat(sprintf("  - %s\n", w))
  }

  if (x$total_files > 0) {
    cat("\nSample Files to be downloaded (Inspect all with plan$files):\n")
    print(utils::head(x$files[, c("model", "scenario", "variable", "start_year", "end_year", "filename")], 5))
    if (x$total_files > 5) {
      cat(sprintf("... and %d more file(s).\n", x$total_files - 5))
    }
  }
  cat("===========================================\n")
  invisible(x)
}

#' Summary S3 Method for basd_plan
#' @param object Object of class \code{basd_plan}.
#' @param ... Additional arguments (unused).
#' @return Invisibly returns \code{object}.
#' @export
summary.basd_plan <- function(object, ...) {
  cat("===========================================\n")
  cat("    BASD-CMIP6-PE Plan Breakdown Matrix    \n")
  cat("===========================================\n")
  if (object$total_files == 0) {
    cat("No matching files in plan.\n")
    return(invisible(object))
  }

  cat("\nTarget Files per [Model x Scenario]:\n")
  print(table(object$files$model, object$files$scenario))

  cat("\nTarget Files per [Variable x Scenario]:\n")
  print(table(object$files$variable, object$files$scenario))
  cat("===========================================\n")
  invisible(object)
}

#' Convert basd_plan to Data Frame
#' @param x Object of class \code{basd_plan}.
#' @param row.names Unused.
#' @param optional Unused.
#' @param ... Additional arguments (unused).
#' @return A \code{data.frame} containing the planned files and metadata.
#' @export
as.data.frame.basd_plan <- function(x, row.names = NULL, optional = FALSE, ...) {
  x$files
}
