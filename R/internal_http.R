# Decoupled HTTP Client Layer

# Perform HTTP GET Request
basd_http_get <- function(url) {
  ua <- httr::user_agent(basd_get_config("user_agent"))
  t_out <- httr::timeout(basd_get_config("timeout"))
  max_retries <- basd_get_config("max_retries")

  res <- NULL
  attempt <- 1
  while (attempt <= max_retries && is.null(res)) {
    res <- tryCatch({
      r <- httr::GET(url, ua, t_out)
      httr::stop_for_status(r)
      r
    }, error = function(e) {
      if (attempt == max_retries) {
        basd_log("WARN", "HTTP GET failed for URL %s: %s", url, e$message)
        return(NULL)
      }
      Sys.sleep(1)
      NULL
    })
    attempt <- attempt + 1
  }
  res
}

# Perform HTTP HEAD Request to inspect remote file metadata
basd_http_head <- function(url) {
  ua <- httr::user_agent(basd_get_config("user_agent"))
  t_out <- httr::timeout(30)

  tryCatch({
    r <- httr::HEAD(url, ua, t_out)
    if (httr::status_code(r) == 200) {
      headers <- httr::headers(r)
      size <- suppressWarnings(as.numeric(headers[["content-length"]]))
      list(status = 200, size = size, headers = headers)
    } else {
      list(status = httr::status_code(r), size = NA_real_, headers = list())
    }
  }, error = function(e) {
    list(status = 500, size = NA_real_, error = e$message)
  })
}

# Perform HTTP File Download to Disk with Retry Logic and HTTP Status Check
basd_http_download <- function(url, destfile) {
  ua <- httr::user_agent(basd_get_config("user_agent"))
  t_out <- httr::timeout(basd_get_config("timeout"))
  max_retries <- basd_get_config("max_retries")

  success <- FALSE
  attempt <- 1
  while (attempt <= max_retries && !success) {
    success <- tryCatch({
      r <- httr::GET(url, httr::write_disk(destfile, overwrite = TRUE), ua, t_out)
      httr::stop_for_status(r)
      TRUE
    }, error = function(e) {
      basd_log("WARN", "Download attempt %d/%d failed for %s: %s", attempt, max_retries, basename(destfile), e$message)
      if (file.exists(destfile)) unlink(destfile)
      Sys.sleep(2)
      FALSE
    })
    attempt <- attempt + 1
  }
  success
}
