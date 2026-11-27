# Generic Remote Server HTML Index Parser

# Parse HTML Directory Index Page
basd_parse_html_index <- function(html_content, base_url) {
  page <- NULL
  if (inherits(html_content, "response")) {
    html_str <- tryCatch(httr::content(html_content, "text", encoding = "UTF-8"), error = function(e) NULL)
    if (!is.null(html_str)) {
      page <- tryCatch(rvest::read_html(html_str), error = function(e) NULL)
    }
  } else if (is.character(html_content)) {
    page <- tryCatch(rvest::read_html(html_content), error = function(e) NULL)
  } else {
    page <- html_content
  }

  if (is.null(page)) {
    return(list(dirs = character(0), files = character(0)))
  }

  nodes <- rvest::html_elements(page, "a")
  links <- rvest::html_attr(nodes, "href")
  links <- stats::na.omit(links)

  # Remove query parameters, self/parent links, and absolute path parent links starting with /
  links <- links[!grepl("^\\?", links)]
  links <- links[!grepl("^/", links)]
  links <- links[!links %in% c("../", "./", "", "/")]
  links <- links[!grepl("^http://|^https://", links) | grepl(base_url, links, fixed = TRUE)]

  is_dir <- grepl("/$", links)

  dirs <- gsub("/$", "", links[is_dir])
  files <- links[!is_dir]

  list(
    dirs = unique(dirs),
    files = unique(files)
  )
}
