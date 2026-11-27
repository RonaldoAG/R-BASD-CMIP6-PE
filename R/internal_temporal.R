# Unified Temporal Resolution and Interval Planning Engine

# Normalize Temporal Request Ranges (Supports year, period, or periods list)
basd_normalize_temporal_range <- function(year = NULL, period = NULL, periods = NULL) {
  if (is.null(year) && is.null(period) && is.null(periods)) {
    return(NULL)
  }

  period_list <- list()

  if (!is.null(periods)) {
    if (!is.list(periods) || length(periods) == 0) {
      basd_log("ERROR", "Parameter 'periods' must be a non-empty list of period vectors, e.g. list(c(1981, 2010), c(2021, 2050)).")
    }
    for (p in periods) {
      if (!is.numeric(p) || length(p) == 0 || any(is.na(p))) {
        basd_log("ERROR", "Each element in 'periods' must be a non-missing numeric vector.")
      }
      period_list[[length(period_list) + 1]] <- list(start_year = min(p), end_year = max(p))
    }
  } else if (!is.null(period)) {
    if (!is.numeric(period) || length(period) == 0 || any(is.na(period))) {
      basd_log("ERROR", "Parameter 'period' must be a non-missing numeric vector (e.g. c(2020, 2050)).")
    }
    period_list[[1]] <- list(start_year = min(period), end_year = max(period))
  } else if (!is.null(year)) {
    if (!is.numeric(year) || length(year) == 0 || any(is.na(year))) {
      basd_log("ERROR", "Parameter 'year' must be a non-missing numeric year (e.g. 2030).")
    }
    period_list[[1]] <- list(start_year = min(year), end_year = max(year))
  }

  period_list
}

# Resolve Catalog Files Required to Cover Requested Temporal Range(s)
basd_resolve_temporal_plan <- function(catalog_df, year = NULL, period = NULL, periods = NULL) {
  period_list <- basd_normalize_temporal_range(year = year, period = period, periods = periods)

  if (is.null(period_list) || length(period_list) == 0) {
    return(catalog_df)
  }

  if (nrow(catalog_df) == 0) {
    return(catalog_df)
  }

  matching_indices <- integer(0)

  for (pr in period_list) {
    user_start <- pr$start_year
    user_end <- pr$end_year

    # Mathematical interval overlap condition: (file_start <= user_end) AND (file_end >= user_start)
    mask <- (catalog_df$start_year <= user_end) & (catalog_df$end_year >= user_start)
    matching_indices <- unique(c(matching_indices, which(mask)))
  }

  matched_df <- catalog_df[sort(matching_indices), , drop = FALSE]

  if (nrow(matched_df) == 0) {
    basd_log("WARN", "No remote files cover the requested temporal criteria.")
  } else {
    basd_log("INFO", "Resolved %d file(s) covering requested temporal criteria.", nrow(matched_df))
  }

  matched_df
}
