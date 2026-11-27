# basdcmip6pe 0.2.0

* Consolidated repository structure uniting package source, technical Quarto guide, practical examples, bundled test data (`inst/extdata/`), and CI/CD workflows.
* Package standardized as `basdcmip6pe` with primary author and maintainer Ronaldo Anticona Guillen.
* Introduced formal CF-1.7 Output Standardization Engine (`basd_cf_normalize()`, `basd_cf_validate()`, `basd_cf_global_atts()`, `basd_cf_post_write_atts()`).
* Normalized variable attributes: UDUNITS-2 pure-ASCII units (`degC`, `mm`), CF standard names (`lwe_thickness_of_precipitation_amount`, `air_temperature`), and `cell_methods`.
* Added `mask_points` support to both `basd_plan()` and `basd_crop()`, in-memory `sf`/`SpatVector` handling in plan/download prefixes, resilient variable inference for prefixed NetCDF filenames, and HTTP status verification during downloads.
* Bundled lightweight Piura basin shapefile (`piuravf_wgs.shp`) and CF-1.7 sample NetCDF (`sample_piura_pr.nc`) under `inst/extdata/` for out-of-the-box offline reproducibility.
* Updated R version dependency requirement to `R (>= 4.2.0)`.

# basdcmip6pe 0.1.0

* Initial release for discovering, planning, downloading, and spatially cropping bias-adjusted CMIP6 daily climate data for Peru and Ecuador (BASD-CMIP6-PE; DOI: 10.5880/PIK.2023.001).
* Domain bounding box configured to 19°S–2°N, 82°W–67°W, 0.1° resolution, strictly in WGS84 (`EPSG:4326`).
* Object-oriented S3 pipeline featuring `basd_catalog`, `basd_plan`, `basd_download`, and `basd_crop`.
* Unified temporal API supporting `year`, `period`, and `periods` list for historical baseline and future scenario comparisons.
* Universal vector and point coordinate support (`.shp`, `.gpkg`, `sf`, `SpatVector`, `lon`/`lat`, multi-point tables).
* Decoupled HTTP transport layer with HTTP `HEAD` remote file integrity verification and cache management.
