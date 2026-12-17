##########################################################################################
# COOKIE BANNER
##########################################################################################
#' @title Set the address of the cookie banner
#' @description Sets the address of the cookie banner shared by the sites of
#'   sedzinfo.github.io.
#' @noRd
#' @examples
#' \dontrun{
#' consent_script
#' }
consent_script <- "https://sedzinfo.github.io/consent.js"
##########################################################################################
# SHARED FILES
##########################################################################################
#' @title Set the address of the files shared by the apps
#' @description Sets the address on sedzinfo.github.io of the files shared by the Shiny apps.
#' @details The scripts and stylesheets that several apps use (the Google Analytics events,
#'   the keep-alive pings) are kept once, in the shiny folder of the sedzinfo.github.io
#'   repository, and each app loads them from there: a fix reaches every app without
#'   deploying it again.
#' @noRd
#' @examples
#' \dontrun{
#' shared_url
#' paste0(shared_url, "apps.css")
#' }
shared_url <- "https://sedzinfo.github.io/shiny/"
##########################################################################################
# SHARED STYLESHEET
##########################################################################################
#' @title Link the stylesheet shared by the Shiny apps
#' @description Links `https://sedzinfo.github.io/shiny/apps.css` in the head of the page,
#'   before the app's own stylesheets.
#' @details Shiny puts the head after the stylesheets of Bootstrap and of the inputs, so the
#'   page loads those, then this, then the app's own, which can override it.
#' @return `link` tag for the head of the page
#' @noRd
#' @examples
#' \dontrun{
#' # a link tag for the head of the page
#' shared_css()
#' }
shared_css <- function() {
  result <- tags$link(rel = "stylesheet", href = paste0(shared_url, "apps.css"))
  return(result)
}
##########################################################################################
# GOOGLE ANALYTICS
##########################################################################################
#' @title Add Google Analytics for the public deployment
#' @description Loads the cookie banner shared with the sites of sedzinfo.github.io, which
#'   loads Google Analytics only after the visitor accepts, and the script shared by the apps
#'   that reports the tabs and the CSV downloads of the app as pages and downloads.
#' @details The banner has the navy of those sites; the script is
#'   `https://sedzinfo.github.io/shiny/analytics.js`.
#' @return `tagList` for the head of the page
#' @keywords internal
#' @examples
#' golemcrypto:::analytics_resources()
analytics_resources <- function() {
  result <- tagList(
    tags$script(src = consent_script, defer = NA),
    tags$script(src = paste0(shared_url, "analytics.js"))
  )
  return(result)
}
##########################################################################################
# FOOTER
##########################################################################################
#' @title Build the footer with the links of the cookie banner
#' @description Builds a footer whose "Cookie settings" link opens the banner again, so that
#'   visitors can change their choice at any time, as the privacy note promises.
#' @return `div` for the bottom of the page
#' @keywords internal
#' @examples
#' golemcrypto:::analytics_footer()
analytics_footer <- function() {
  result <- div(
    class = "text-center small py-3",
    tags$a(href = "#cookie-settings", "Cookie settings"),
    HTML(" &middot; "),
    tags$a(href = "https://sedzinfo.github.io/privacy.html", "Privacy")
  )
  return(result)
}
