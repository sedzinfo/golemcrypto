##########################################################################################
# RETURNS CALENDAR TAB: UI
##########################################################################################
#' @title Build the Returns calendar tab
#' @description Builds a button that downloads the monthly returns as CSV, and a heatmap of
#'   the monthly returns of the coin selected in the Timeseries tab.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(
#'   golemcrypto:::mod_returns_calendar_ui(id = "returns_calendar")
#' )
mod_returns_calendar_ui <- function(id) {
  ns <- NS(id)
  result <- tagList(
    div(
      class = "d-flex align-items-center gap-3",
      helpText("Coin selected in the Timeseries tab"),
      downloadButton(ns("csv"), "CSV", class = "btn-sm")
    ),
    shinycssloaders::withSpinner(
      # the rest of the window below the controls, with a minimum in styles.css
      plotly::plotlyOutput(ns("plot"), width = "100%", height = "calc(100vh - 130px)")
    )
  )
  return(result)
}
##########################################################################################
# RUN THE RETURNS CALENDAR TAB
##########################################################################################
#' @title Run the Returns calendar tab
#' @description Renders the monthly returns of the coin selected in the Timeseries tab,
#'   reusing its price history instead of downloading it again, and serves them as CSV.
#' @details The CSV file is named like `bitcoin-btc-monthly-returns-2026-10-24.csv`, with a
#'   `year` column and one column per month.
#' @param id module namespace id, a string, must match the id used in
#'   [mod_returns_calendar_ui()]
#' @param history reactive returning the price history of the selected coin, from
#'   [mod_timeseries_server()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @importFrom plotly renderPlotly
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2022-01-01") + 0:899,
#'   close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
#' )
#' ui <- shiny::fluidPage(
#'   golemcrypto:::mod_returns_calendar_ui(id = "returns_calendar")
#' )
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_returns_calendar_server(
#'     id = "returns_calendar",
#'     history = shiny::reactive(history),
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_returns_calendar_server <- function(id, history, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    calendar <- reactive({
      validate(need(history(), "Data not available for this coin"))
      compute_monthly_returns(history = history())
    })

    output$plot <- plotly::renderPlotly({
      validate(need(any(!is.na(calendar())), "Not enough history for monthly returns (needs at least two months)"))
      plot_returns_calendar(calendar = calendar(), label = unique(history()$name_symbol), mode = dark_mode())
    })

    output$csv <- generate_csv_download(
      data = reactive(data.frame(year = as.integer(rownames(calendar())), calendar(), check.names = FALSE, row.names = NULL)),
      stem = reactive(paste0(generate_file_stem(label = unique(history()$name_symbol)), "-monthly-returns"))
    )
  })
  return(result)
}
