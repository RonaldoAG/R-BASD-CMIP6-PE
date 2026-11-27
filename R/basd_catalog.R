#' Query Remote Catalog of BASD-CMIP6-PE Files
#'
#' Dynamically inspects the remote PIK Potsdam server HTML directory indices to auto-discover
#' available scenarios, GCM models, variables, period ranges, and NetCDF files without downloading.
#'
#' @param models Character vector of GCM models (e.g. \code{c("GFDL-ESM4", "MPI-ESM1-2-HR")}) or \code{NULL}/\code{"all"}.
#' @param scenarios Character vector of emission scenarios (\code{c("historical", "ssp126", "ssp370", "ssp585")}) or \code{NULL}/\code{"all"}.
#' @param variables Character vector of climate variables (\code{c("pr", "tas", "tasmax", "tasmin")}) or \code{NULL}/\code{"all"}.
#' @param year Numeric scalar year (e.g. \code{2030}) or \code{NULL}.
#' @param period Numeric vector of start and end years (e.g. \code{c(2020, 2050)}) or \code{NULL}.
#' @param periods List of numeric period vectors (e.g. \code{list(c(1981, 2010), c(2021, 2050))}) or \code{NULL}.
#' @return An S3 object of class \code{basd_catalog} containing discovered file metadata,
#'   unique models, scenarios, variables, and total file count.
#' @export
#' @examples
#' \donttest{
#' if (interactive()) {
#'   cat_info <- basd_catalog(
#'     models = "GFDL-ESM4",
#'     scenarios = "ssp126",
#'     variables = "pr",
#'     period = c(2020, 2030)
#'   )
#'   print(cat_info)
#'   summary(cat_info)
#'   df <- as.data.frame(cat_info)
#' }
#' }
basd_catalog <- function(models = NULL,
                         scenarios = NULL,
                         variables = NULL,
                         year = NULL,
                         period = NULL,
                         periods = NULL) {
  params <- basd_validate_inputs(
    models = models,
    scenarios = scenarios,
    variables = variables,
    year = year,
    period = period,
    periods = periods
  )

  base_url <- basd_get_config("base_url")
  basd_log("INFO", "Discovering remote server catalog at %s...", base_url)

  res_base <- basd_http_get(base_url)
  if (is.null(res_base)) {
    basd_log("ERROR", "Could not connect to PIK Potsdam base URL: %s", base_url)
  }

  parsed_base <- basd_parse_html_index(res_base, base_url)
  avail_scenarios <- parsed_base$dirs

  if (!is.null(params$scenarios) && !identical(params$scenarios, "all")) {
    target_scenarios <- intersect(avail_scenarios, params$scenarios)
    if (length(target_scenarios) == 0) {
      basd_log(
        "ERROR",
        "None of the requested scenarios (%s) were found on server. Available: %s",
        paste(params$scenarios, collapse = ", "),
        paste(avail_scenarios, collapse = ", ")
      )
    }
  } else {
    target_scenarios <- avail_scenarios
  }

  catalog_records <- list()

  for (scen in target_scenarios) {
    scen_url <- basd_url_scenario(scen)
    res_scen <- basd_http_get(scen_url)
    if (is.null(res_scen)) next

    parsed_scen <- basd_parse_html_index(res_scen, scen_url)
    avail_models <- parsed_scen$dirs

    if (!is.null(params$models) && !identical(params$models, "all")) {
      target_models <- intersect(avail_models, params$models)
    } else {
      target_models <- avail_models
    }

    for (mod in target_models) {
      mod_url <- basd_url_model(scen, mod)
      res_mod <- basd_http_get(mod_url)
      if (is.null(res_mod)) next

      parsed_mod <- basd_parse_html_index(res_mod, mod_url)
      nc_files <- parsed_mod$files[grepl("\\.nc$", parsed_mod$files, ignore.case = TRUE)]

      for (fname in nc_files) {
        meta <- basd_parse_filename(fname)
        if (is.null(meta)) next

        if (!is.null(params$variables) && !meta$variable %in% params$variables) next

        meta$scenario <- scen
        meta$model <- mod
        meta$url <- basd_url_file(scen, mod, fname)

        catalog_records[[length(catalog_records) + 1]] <- meta
      }
    }
  }

  df_cat <- if (length(catalog_records) > 0) {
    do.call(rbind, lapply(catalog_records, as.data.frame, stringsAsFactors = FALSE))
  } else {
    data.frame(
      filename = character(0),
      model_slug = character(0),
      member = character(0),
      experiment = character(0),
      variable = character(0),
      frequency = character(0),
      start_year = integer(0),
      end_year = integer(0),
      scenario = character(0),
      model = character(0),
      url = character(0),
      stringsAsFactors = FALSE
    )
  }

  df_cat <- basd_resolve_temporal_plan(
    df_cat,
    year = params$year,
    period = params$period,
    periods = params$periods
  )

  obj <- list(
    data = df_cat,
    files = df_cat,
    scenarios = unique(df_cat$scenario),
    models = unique(df_cat$model),
    variables = unique(df_cat$variable),
    count = nrow(df_cat),
    total_files = nrow(df_cat)
  )
  class(obj) <- "basd_catalog"
  obj
}

# Helper to truncate long character vectors for clean console rendering
.format_summary_list <- function(vec, max_show = 3) {
  if (length(vec) == 0) return("None")
  if (length(vec) <= max_show) {
    sprintf("%d (%s)", length(vec), paste(vec, collapse = ", "))
  } else {
    head_items <- paste(vec[1:max_show], collapse = ", ")
    sprintf("%d (%s, +%d more)", length(vec), head_items, length(vec) - max_show)
  }
}

#' Print S3 Method for basd_catalog
#' @param x Object of class \code{basd_catalog}.
#' @param ... Additional arguments (unused).
#' @return Invisibly returns \code{x}.
#' @export
print.basd_catalog <- function(x, ...) {
  cat("===========================================\n")
  cat("         BASD-CMIP6-PE Remote Catalog       \n")
  cat("===========================================\n")
  cat(sprintf("Models           : %s\n", .format_summary_list(x$models)))
  cat(sprintf("Scenarios        : %s\n", .format_summary_list(x$scenarios)))
  cat(sprintf("Variables        : %s\n", .format_summary_list(x$variables)))
  cat("-------------------------------------------\n")
  cat(sprintf("Discovered Files : %d\n", x$total_files))

  if (x$total_files > 0) {
    cat("\nSample Files (Inspect all with as.data.frame(catalog)):\n")
    print(utils::head(x$files[, c("model", "scenario", "variable", "start_year", "end_year", "filename")], 5))
    if (x$total_files > 5) {
      cat(sprintf("... and %d more file(s).\n", x$total_files - 5))
    }
  }
  cat("===========================================\n")
  invisible(x)
}

#' Summary S3 Method for basd_catalog
#' @param object Object of class \code{basd_catalog}.
#' @param ... Additional arguments (unused).
#' @return Invisibly returns \code{object}.
#' @export
summary.basd_catalog <- function(object, ...) {
  cat("===========================================\n")
  cat("     BASD-CMIP6-PE Catalog Matrix Summary  \n")
  cat("===========================================\n")
  if (object$total_files == 0) {
    cat("No matching files found.\n")
    return(invisible(object))
  }

  cat("\nFiles per [Model x Scenario]:\n")
  print(table(object$files$model, object$files$scenario))

  cat("\nFiles per [Variable x Scenario]:\n")
  print(table(object$files$variable, object$files$scenario))
  cat("===========================================\n")
  invisible(object)
}

#' Convert basd_catalog to Data Frame
#' @param x Object of class \code{basd_catalog}.
#' @param row.names Unused.
#' @param optional Unused.
#' @param ... Additional arguments (unused).
#' @return A \code{data.frame} listing all matched remote NetCDF files and their metadata.
#' @export
as.data.frame.basd_catalog <- function(x, row.names = NULL, optional = FALSE, ...) {
  x$files
}
