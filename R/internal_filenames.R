# CMIP6 Filename Parser and Metadata Extractor

# Parse a CMIP6 NetCDF Filename into Metadata
basd_parse_filename <- function(filename) {
  if (!is.character(filename) || length(filename) != 1 || !nzchar(filename)) {
    return(NULL)
  }
  fname <- basename(filename)

  clean_name <- sub("\\.nc$", "", fname, ignore.case = TRUE)
  parts <- strsplit(clean_name, "_")[[1]]

  if (length(parts) < 7) {
    return(NULL)
  }

  start_year <- suppressWarnings(as.integer(parts[6]))
  end_year <- suppressWarnings(as.integer(parts[7]))
  if (is.na(start_year) || is.na(end_year)) {
    return(NULL)
  }

  list(
    filename = fname,
    model_slug = parts[1],
    member = parts[2],
    experiment = parts[3],
    variable = parts[4],
    frequency = parts[5],
    start_year = start_year,
    end_year = end_year
  )
}
