# Cache and Download Transfer Engine

# Check Remote File Integrity vs Local File
basd_check_cache <- function(url, destfile, overwrite = FALSE) {
  if (overwrite) return(FALSE)

  if (!file.exists(destfile)) return(FALSE)

  local_size <- file.size(destfile)
  if (is.na(local_size) || local_size == 0) return(FALSE)

  remote_meta <- basd_http_head(url)

  if (remote_meta$status == 200 && !is.na(remote_meta$size)) {
    if (local_size == remote_meta$size) {
      basd_log("DEBUG", "File already cached: %s (%d bytes)", basename(destfile), local_size)
      return(TRUE)
    } else {
      basd_log(
        "WARN",
        "Local file size mismatch for %s (Local: %d, Remote: %d). Re-downloading...",
        basename(destfile), local_size, remote_meta$size
      )
      return(FALSE)
    }
  }

  TRUE
}

# Download Single File with Cache and Verification
basd_download_single_file <- function(url, destfile, overwrite = FALSE) {
  dir_path <- dirname(destfile)
  if (!dir.exists(dir_path)) dir.create(dir_path, recursive = TRUE)

  if (basd_check_cache(url, destfile, overwrite = overwrite)) {
    basd_log("INFO", "[CACHE] Skipping %s", basename(destfile))
    return(TRUE)
  }

  basd_log("INFO", "[DOWNLOADING] %s", basename(destfile))
  success <- basd_http_download(url, destfile)

  if (success) {
    basd_log("INFO", "[SUCCESS] Downloaded %s", basename(destfile))
  } else {
    basd_log("ERROR", "[FAILED] Failed to download %s", basename(destfile))
  }
  success
}
