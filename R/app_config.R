##########################################################################################
# FILES OF THE APP
##########################################################################################
#' @title Find a file installed with the package
#' @description Finds a file of `inst/` in the installed package, as [system.file()] does.
#' @param ... character vectors with the subdirectories and file name, as in [system.file()]
#' @return full path, or `""` when the file does not exist
#' @noRd
#' @examples
#' \dontrun{
#' app_sys("app/www")
#' }
app_sys <- function(...) {
  result <- system.file(..., package = "golemcrypto")
  return(result)
}
