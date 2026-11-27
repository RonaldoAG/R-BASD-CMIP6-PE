# Structured Logging System
basd_log <- function(level = c("INFO", "DEBUG", "WARN", "ERROR"), msg, ...) {
  level <- match.arg(level)
  current_level <- basd_get_config("log_level")

  levels_order <- c("DEBUG" = 1, "INFO" = 2, "WARN" = 3, "ERROR" = 4)

  if (levels_order[[level]] < levels_order[[current_level]]) {
    return(invisible(NULL))
  }

  formatted_msg <- if (length(list(...)) > 0) sprintf(msg, ...) else as.character(msg)
  timestamp <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  prefix <- sprintf("[%s] [%s] ", timestamp, level)
  full_msg <- paste0(prefix, formatted_msg)

  if (level == "ERROR") {
    stop(full_msg, call. = FALSE)
  } else if (level == "WARN") {
    warning(full_msg, call. = FALSE)
  } else {
    message(full_msg)
  }
  invisible(full_msg)
}
