#' Standalone Spatial Cropping and CF-1.7 Standardization for NetCDF Climate Files
#'
#' Crops or extracts point time series from a downloaded BASD-CMIP6-PE NetCDF file to a spatial boundary
#' (\code{.shp}, \code{.gpkg}, \code{sf}, \code{SpatVector}) or point coordinate(s) (\code{lon}/\code{lat} or \code{point})
#' in WGS84 (\code{EPSG:4326}), applying full CF-1.7 metadata normalization.
#'
#' @param ncdf_file Character path to input NetCDF file.
#' @param vector_file Path to vector file (\code{.shp}, \code{.gpkg}), or in-memory spatial object (\code{sf}, \code{sfc}, \code{SpatVector}).
#' @param point Spatial point coordinate(s) in WGS84: length-2 numeric vector \code{c(lon, lat)}, \code{data.frame}, \code{matrix}, or \code{list} of coordinate pairs.
#' @param lon Numeric scalar longitude coordinate (e.g. \code{-80.63}). Must be paired with \code{lat}.
#' @param lat Numeric scalar latitude coordinate (e.g. \code{-5.19}). Must be paired with \code{lon}.
#' @param output_file Destination file path for cropped NetCDF file. If \code{NULL}, prepends \code{"cropped_"} in the input file's directory.
#' @param overwrite Logical. Whether to overwrite an existing output file. Defaults to \code{TRUE}.
#' @param mask_points Logical. When multiple points are supplied via \code{point}, whether to mask intermediate cells outside the points to \code{NA}. Defaults to \code{FALSE}.
#' @return Character string giving the path to the generated cropped NetCDF file (or \code{NULL} if cropping fails).
#' @export
#' @examples
#' sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
#' if (nzchar(sample_nc)) {
#'   out_nc <- file.path(tempdir(), "piura_subset.nc")
#'   res <- basd_crop(
#'     ncdf_file = sample_nc,
#'     lon = -80.63,
#'     lat = -5.19,
#'     output_file = out_nc,
#'     overwrite = TRUE
#'   )
#' }
basd_crop <- function(ncdf_file,
                      vector_file = NULL,
                      point = NULL,
                      lon = NULL,
                      lat = NULL,
                      output_file = NULL,
                      overwrite = TRUE,
                      mask_points = FALSE) {
  if (!is.character(ncdf_file) || length(ncdf_file) != 1 || !file.exists(ncdf_file)) {
    basd_log("ERROR", "Input NetCDF file not found at path: %s", as.character(ncdf_file))
  }
  if (xor(is.null(lon), is.null(lat))) {
    basd_log("ERROR", "Both 'lon' and 'lat' must be provided together when specifying point coordinates.")
  }

  if (is.null(output_file)) {
    output_file <- file.path(dirname(ncdf_file), paste0("cropped_", basename(ncdf_file)))
  }

  if (file.exists(output_file) && !overwrite) {
    basd_log("INFO", "Cropped file already exists at %s. Skipping (overwrite = FALSE).", output_file)
    return(output_file)
  }

  sp_vec <- basd_read_vector(vector_input = vector_file, point = point, lon = lon, lat = lat)
  if (is.null(sp_vec)) {
    basd_log("ERROR", "No valid vector boundary or point coordinates supplied for cropping.")
  }

  spatial_desc <- if (!is.null(lon) && !is.null(lat)) {
    sprintf("Point [lon=%.4f, lat=%.4f]", lon, lat)
  } else if (!is.null(point)) {
    if (is.matrix(point) || is.data.frame(point)) {
      sprintf("Multiple points (n=%d)", nrow(point))
    } else if (is.list(point)) {
      sprintf("Multiple points (n=%d)", length(point))
    } else {
      sprintf("Point [lon=%.4f, lat=%.4f]", point[1], point[2])
    }
  } else if (!is.null(vector_file)) {
    if (is.character(vector_file)) basename(vector_file) else sprintf("<%s>", class(vector_file)[1])
  } else {
    "spatial subset"
  }

  basd_crop_raster(
    ncdf_file,
    sp_vec,
    output_file,
    spatial_desc = spatial_desc,
    mask_points = isTRUE(mask_points)
  )
}
