# Universal Spatial Vector Engine and Raster Crop Helpers

# Resolve Climate Variable Name from Filename or SpatRaster Metadata
basd_infer_variable_name <- function(raster_file, r = NULL) {
  supported <- basd_get_config("supported_variables")
  clean_base <- sub("\\.nc$", "", basename(raster_file), ignore.case = TRUE)
  parts <- strsplit(clean_base, "_")[[1]]

  # Standard CMIP6 filename position 4 (model_member_scenario_var_freq_start_end)
  if (length(parts) >= 4 && parts[4] %in% supported) {
    return(parts[4])
  }

  # Fallback 1: Match token in prefixed/custom filename (e.g. cropped_..._pr_daily_...)
  token_matches <- intersect(rev(parts), supported)
  if (length(token_matches) >= 1) {
    return(token_matches[1])
  }

  # Fallback 2: Inspect SpatRaster variable names
  if (!is.null(r)) {
    vnames <- tryCatch(terra::varnames(r), error = function(e) character(0))
    vnames <- vnames[nzchar(vnames)]
    var_matches <- intersect(vnames, supported)
    if (length(var_matches) >= 1) {
      return(var_matches[1])
    }
    if (length(vnames) >= 1) {
      return(vnames[1])
    }
  }

  ""
}

# Read and Standardize Any Vector or Point Input into WGS84 SpatVector
basd_read_vector <- function(vector_input = NULL, point = NULL, lon = NULL, lat = NULL) {
  domain <- basd_get_config("domain")
  target_crs <- basd_get_config("default_crs")

  sp_vec <- NULL

  if (xor(is.null(lon), is.null(lat))) {
    basd_log("ERROR", "Both 'lon' and 'lat' must be provided together when specifying point coordinates.")
  }

  # Handle point coordinates: lon & lat or point = c(lon, lat)
  if (!is.null(lon) && !is.null(lat)) {
    if (!is.numeric(lon) || !is.numeric(lat) || length(lon) != 1 || length(lat) != 1 || is.na(lon) || is.na(lat)) {
      basd_log("ERROR", "Parameters 'lon' and 'lat' must be single non-missing numeric coordinates.")
    }
    point <- c(lon, lat)
  }

  if (!is.null(point)) {
    if (is.list(point) && !is.data.frame(point)) {
      if (length(point) > 0 && all(vapply(point, function(p) is.numeric(p) && length(p) == 2 && !any(is.na(p)), logical(1)))) {
        point <- do.call(rbind, lapply(point, function(p) data.frame(lon = p[1], lat = p[2])))
      } else {
        basd_log("ERROR", "If 'point' is a list, each element must be a non-missing numeric vector of length 2: c(lon, lat).")
      }
    }

    if (is.matrix(point) || is.data.frame(point)) {
      pt_df <- as.data.frame(point, stringsAsFactors = FALSE)
      if (nrow(pt_df) == 0) {
        basd_log("ERROR", "Data frame or matrix supplied to 'point' must contain at least one row.")
      }
      lon_cols <- c("lon", "longitude", "x", "Longitude", "Lon", "LON")
      lat_cols <- c("lat", "latitude", "y", "Latitude", "Lat", "LAT")

      lon_col <- intersect(names(pt_df), lon_cols)
      lat_col <- intersect(names(pt_df), lat_cols)

      if (length(lon_col) == 1 && length(lat_col) == 1) {
        pt_df <- pt_df[, c(lon_col, lat_col), drop = FALSE]
        names(pt_df) <- c("lon", "lat")
      } else if (ncol(pt_df) == 2) {
        names(pt_df) <- c("lon", "lat")
      } else {
        basd_log("ERROR", "Data frame or matrix for 'point' must have 2 columns or columns named 'lon' and 'lat'.")
      }

      pt_df$lon <- suppressWarnings(as.numeric(pt_df$lon))
      pt_df$lat <- suppressWarnings(as.numeric(pt_df$lat))
      if (any(is.na(pt_df$lon)) || any(is.na(pt_df$lat))) {
        basd_log("ERROR", "Point coordinates contain missing or non-numeric values.")
      }

      for (i in seq_len(nrow(pt_df))) {
        p_lon <- pt_df$lon[i]
        p_lat <- pt_df$lat[i]
        if (p_lon < domain$xmin || p_lon > domain$xmax || p_lat < domain$ymin || p_lat > domain$ymax) {
          basd_log("WARN", "Point coordinate #%d (lon: %.2f, lat: %.2f) falls outside the BASD-CMIP6-PE domain.", i, p_lon, p_lat)
        }
      }

      sp_vec <- terra::vect(pt_df, geom = c("lon", "lat"), crs = target_crs)
      return(sp_vec)
    }

    if (is.numeric(point)) {
      if (length(point) != 2 || any(is.na(point))) {
        basd_log("ERROR", "Parameter 'point' must be a non-missing numeric vector of length 2: c(longitude, latitude).")
      }
      p_lon <- point[1]
      p_lat <- point[2]

      if (p_lon < domain$xmin || p_lon > domain$xmax || p_lat < domain$ymin || p_lat > domain$ymax) {
        basd_log(
          "WARN",
          "Point coordinate (lon: %.2f, lat: %.2f) falls outside the BASD-CMIP6-PE domain [%.1f, %.1f W, %.1f S, %.1f N].",
          p_lon, p_lat, abs(domain$xmin), abs(domain$xmax), abs(domain$ymin), domain$ymax
        )
      } else {
        basd_log("INFO", "Point coordinate (lon: %.2f, lat: %.2f) validated within domain bounds.", p_lon, p_lat)
      }

      pt_df <- data.frame(lon = p_lon, lat = p_lat)
      sp_vec <- terra::vect(pt_df, geom = c("lon", "lat"), crs = target_crs)
      return(sp_vec)
    }

    basd_log("ERROR", "Unsupported format for 'point'. Expected numeric vector, list of points, matrix, or data.frame.")
  }

  if (is.null(vector_input)) return(NULL)

  if (is.character(vector_input)) {
    if (length(vector_input) != 1 || !file.exists(vector_input)) {
      basd_log("ERROR", "Vector file not found at path: %s", as.character(vector_input))
    }
    ext <- tolower(tools::file_ext(vector_input))
    if (!ext %in% c("shp", "gpkg", "geojson", "kml")) {
      basd_log("WARN", "File extension '.%s' may not be standard, trying to parse vector...", ext)
    }
    sp_vec <- tryCatch({
      terra::vect(vector_input)
    }, error = function(e) {
      sf_obj <- sf::st_read(vector_input, quiet = TRUE)
      terra::vect(sf_obj)
    })
  } else if (inherits(vector_input, "sf") || inherits(vector_input, "sfc")) {
    sp_vec <- terra::vect(vector_input)
  } else if (inherits(vector_input, "SpatVector")) {
    sp_vec <- vector_input
  } else {
    basd_log(
      "ERROR",
      "Unsupported spatial vector object type: %s. Expected path (.shp/.gpkg), sf, SpatVector, or point coordinates.",
      class(vector_input)[1]
    )
  }

  current_crs <- terra::crs(sp_vec)
  if (is.na(current_crs) || current_crs == "") {
    basd_log("WARN", "Vector input has missing CRS. Assuming WGS84 (EPSG:4326).")
    terra::crs(sp_vec) <- target_crs
  } else {
    sp_vec <- terra::project(sp_vec, target_crs)
  }

  if (!all(terra::is.valid(sp_vec))) {
    basd_log("INFO", "Repairing invalid geometries in vector input...")
    sp_vec <- terra::makeValid(sp_vec)
  }

  sp_vec
}

# Crop and Mask Raster NetCDF to Vector Geometry or Point Extraction
basd_crop_raster <- function(raster_file, vector_input, output_path, spatial_desc = "", mask_points = FALSE) {
  tryCatch({
    r <- terra::rast(raster_file)

    if (is.na(terra::crs(r)) || terra::crs(r) == "") {
      terra::crs(r) <- basd_get_config("default_crs")
    }

    var_name <- basd_infer_variable_name(raster_file, r)

    geom_type <- terra::geomtype(vector_input)

    if (geom_type == "points") {
      if (length(vector_input) == 1) {
        cell <- terra::cellFromXY(r, terra::crds(vector_input))
        if (is.na(cell)) {
          stop("Requested point coordinate falls outside the extent of the input NetCDF raster.")
        }
        ext_cell <- terra::ext(r, cell)
        r_masked <- terra::crop(r, ext_cell)
      } else {
        r_cropped <- tryCatch(terra::crop(r, vector_input), error = function(e) NULL)
        if (is.null(r_cropped) || any(dim(r_cropped)[1:2] == 0)) {
          cells <- unique(stats::na.omit(terra::cellFromXY(r, terra::crds(vector_input))))
          if (length(cells) == 0) {
            stop("All requested point coordinates fall outside the extent of the input NetCDF raster.")
          }
          ext_cell <- terra::ext(r, cells)
          r_cropped <- terra::crop(r, ext_cell)
        }
        if (isTRUE(mask_points)) {
          r_masked <- terra::mask(r_cropped, vector_input)
        } else {
          r_masked <- r_cropped
        }
      }
    } else {
      r_cropped <- terra::crop(r, vector_input)
      r_masked  <- terra::mask(r_cropped, vector_input)
    }

    # --- CF Output Standardization ---
    r_masked <- basd_cf_normalize(r_masked, var_name)
    cf_atts  <- basd_cf_global_atts(var = var_name, spatial_desc = spatial_desc)

    out_dir <- dirname(output_path)
    if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

    write_varname <- if (nzchar(var_name)) var_name else "data"
    terra::writeCDF(
      r_masked,
      filename = output_path,
      varname = write_varname,
      overwrite = TRUE,
      atts = cf_atts
    )

    basd_cf_post_write_atts(output_path, write_varname)

    basd_log("INFO", "[CROP SUCCESS] Generated spatially subsetted file: %s", basename(output_path))
    output_path
  }, error = function(e) {
    basd_log("ERROR", "Spatial crop failed for %s: %s", basename(raster_file), e$message)
    NULL
  })
}
