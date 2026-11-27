#' @keywords internal
#' @importFrom httr GET HEAD content headers status_code stop_for_status timeout user_agent write_disk
#' @importFrom ncdf4 nc_close nc_open ncatt_put
#' @importFrom rvest html_attr html_elements read_html
#' @importFrom sf st_read
#' @importFrom stats na.omit
#' @importFrom terra cellFromXY crds crop crs crs<- ext geomtype has.time is.valid longnames<- makeValid mask metags<- nlyr project rast units units<- varnames vect writeCDF
#' @importFrom tictoc tic toc
#' @importFrom tools file_ext file_path_sans_ext
#' @importFrom utils head
"_PACKAGE"
