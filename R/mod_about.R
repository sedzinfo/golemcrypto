##########################################################################################
# READ THE TEXT OF THE ABOUT TAB
##########################################################################################
#' @title Read the text of the About tab
#' @description Reads `inst/app/about.md` and fills in how often the data are downloaded
#'   again, so that the text follows `refresh_minutes`, `history_minutes` and
#'   `coins_minutes`.
#' @return Markdown text, as one string
#' @keywords internal
#' @examples
#' cat(substr(golemcrypto:::get_about_text(), 1, 300))
get_about_text <- function() {
  text <- paste(readLines(app_sys("app/about.md"), encoding = "UTF-8"), collapse = "\n")
  values <- c(refresh_minutes = refresh_minutes, history_minutes = history_minutes, coins_hours = coins_minutes / 60)
  for (name in names(values)) {
    text <- gsub(paste0("{{", name, "}}"), values[[name]], text, fixed = TRUE)
  }
  return(text)
}
##########################################################################################
# BUILD THE ABOUT TAB
##########################################################################################
#' @title Build the About tab
#' @description Builds what each tab shows and how its numbers are calculated, from
#'   [get_about_text()], with an example of the linear and log axes of the Compare tab where
#'   the text marks its place.
#' @param id module namespace id, a string
#' @return `div` of Shiny UI elements
#' @importFrom plotly plotlyOutput
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_about_ui(id = "about"))
mod_about_ui <- function(id) {
  ns <- NS(id)
  text <- strsplit(get_about_text(), "<!-- scales example -->", fixed = TRUE)[[1]]
  result <- div(
    class = "about",
    markdown(text[1]),
    plotly::plotlyOutput(ns("example"), width = "100%", height = "340px"),
    if (length(text) > 1) markdown(text[2])
  )
  return(result)
}
##########################################################################################
# ABOUT TAB: SERVER
##########################################################################################
#' @title Run the About tab
#' @description Draws the example of the linear and log axes in the light or dark mode of
#'   the app.
#' @param id module namespace id, a string, must match the id used in [mod_about_ui()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app
#' ui <- shiny::fluidPage(golemcrypto:::mod_about_ui(id = "about"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_about_server(
#'     id = "about",
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_about_server <- function(id, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    output$example <- plotly::renderPlotly(plot_scales(mode = dark_mode()))
  })
  return(result)
}
