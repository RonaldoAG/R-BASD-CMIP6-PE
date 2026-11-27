# Centralized Configuration Management
.basd_config_env <- new.env(parent = emptyenv())

.basd_config_env$base_url <- "https://www.pik-potsdam.de/data/doi/10.5880/PIK.2023.001/BASD-CMIP6-PE/daily/"
.basd_config_env$timeout <- 600
.basd_config_env$max_retries <- 3
.basd_config_env$user_agent <- "basdcmip6pe R Package/0.2.0"
.basd_config_env$supported_variables <- c("pr", "tas", "tasmax", "tasmin")
.basd_config_env$default_crs <- "EPSG:4326"
.basd_config_env$log_level <- "INFO"

# BASD-CMIP6-PE Product Domain Metadata (Peru & Ecuador domain)
.basd_config_env$domain <- list(
  xmin = -82.0,
  xmax = -67.0,
  ymin = -19.0,
  ymax = 2.0,
  resolution = 0.1,
  spatial_crs = "EPSG:4326",
  units = list(
    pr     = "mm",
    tas    = "degC",
    tasmax = "degC",
    tasmin = "degC"
  )
)

# CF-Conventions Metadata Registry
# Source of truth for all NetCDF output attributes produced by basdcmip6pe.
# Standard names verified against CF Standard Name Table v85 (https://cfconventions.org).
# Units verified against UDUNITS-2 database (https://www.unidata.ucar.edu/software/udunits/).
# All strings are pure ASCII to guarantee cross-platform compatibility.
.basd_config_env$cf_metadata <- list(
  pr = list(
    units         = "mm",
    standard_name = "lwe_thickness_of_precipitation_amount",
    long_name     = "Daily Precipitation Amount (Liquid Water Equivalent)",
    missing_value = 1e20,
    cell_methods  = "time: sum"
  ),
  tas = list(
    units         = "degC",
    standard_name = "air_temperature",
    long_name     = "Near-Surface Air Temperature",
    missing_value = 1e20,
    cell_methods  = "time: mean"
  ),
  tasmax = list(
    units         = "degC",
    standard_name = "air_temperature",
    long_name     = "Daily Maximum Near-Surface Air Temperature",
    missing_value = 1e20,
    cell_methods  = "time: maximum"
  ),
  tasmin = list(
    units         = "degC",
    standard_name = "air_temperature",
    long_name     = "Daily Minimum Near-Surface Air Temperature",
    missing_value = 1e20,
    cell_methods  = "time: minimum"
  )
)

# CF Global Attributes written to every output NetCDF
# Conventions: CF-1.7 is the honest minimum given we write crs_wkt (introduced in CF-1.7).
.basd_config_env$cf_global_attrs <- list(
  Conventions = "CF-1.7",
  title       = "BASD-CMIP6-PE: bias-adjusted and statistically downscaled CMIP6 projections over Peru and Ecuador",
  institution = "Potsdam Institute for Climate Impact Research (PIK)",
  project     = "Brazil East Africa Peru India Climate Capacities (B-EPICC)",
  summary     = "CMIP6 daily climate data bias-adjusted and statistically downscaled using ISIMIP3BASD v2.5.1 software and data from regional observational datasets such as RAIN4PE for precipitation and PISCO-temperature for temperatures as reference data",
  contact     = "B-EPICC hydrology team <palomino@pik-potsdam.de> <cafpxl@gmail.com>",
  references  = "Fernandez-Palomino et al. (2023) <https://doi.org/10.5880/pik.2023.001> for BASD-CMIP6-PE dataset",
  source      = "BASD-CMIP6-PE (PIK Potsdam, DOI: 10.5880/PIK.2023.001)",
  comment     = "Spatially subsetted and CF-1.7 normalized by the basdcmip6pe R package v0.2.0 for maximum cross-platform interoperability."
)

# Retrieve Centralized Package Configuration
basd_get_config <- function(key = NULL) {
  if (is.null(key)) {
    return(as.list(.basd_config_env))
  }
  if (!exists(key, envir = .basd_config_env, inherits = FALSE)) {
    return(NULL)
  }
  get(key, envir = .basd_config_env, inherits = FALSE)
}

# Set Package Configuration Option
basd_set_config <- function(key, value) {
  assign(key, value, envir = .basd_config_env)
  invisible(value)
}
