# basdcmip6pe 0.2.0

* Implemented CF-1.7 metadata normalization (`basd_cf_normalize()`, `basd_cf_validate()`, `basd_cf_global_atts()`, `basd_cf_post_write_atts()`) with UDUNITS-2 ASCII units (`mm`, `degC`), CF standard names, and `cell_methods`.
* Added optional `NA` cell masking (`mask_points`) for multi-point extractions in `basd_plan()` and `basd_crop()`.
* Extended spatial target handling in `basd_plan()` and `basd_download()` to support in-memory `sf` and `SpatVector` objects alongside Shapefile and GeoPackage paths.
* Added HTTP status verification during file downloads and variable inference for prefixed NetCDF filenames.
* Included sample hydrological basin boundaries (`piuravf_wgs.shp`) and a CF-1.7 NetCDF subset (`sample_piura_pr.nc`) in `inst/extdata/`.
* Set minimum R version requirement to `R (>= 4.2.0)`.

# basdcmip6pe 0.1.0

* Initial implementation of the S3 workflow (`basd_catalog`, `basd_plan`, `basd_download`, `basd_crop`) for accessing daily bias-adjusted CMIP6 projections over Peru and Ecuador (BASD-CMIP6-PE; DOI: 10.5880/PIK.2023.001).
* Configured geographic domain validation (`19°S–2°N`, `82°W–67°W`, `0.1°` resolution) and automatic CRS projection to `EPSG:4326`.
* Implemented temporal interval matching for `year`, `period`, and `periods` queries.
* Added HTTP `HEAD` content-length caching for batch transfers.
