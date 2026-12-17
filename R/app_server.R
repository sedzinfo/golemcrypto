##########################################################################################
# SERVER
##########################################################################################
#' @title Build the server side of the app
#' @description Wires up the module of each tab.
#' @details The market listings are refreshed every 10 minutes and shared by the Top 100 and
#'   Treemap tabs, and the price history of the coin picked in the Timeseries tab is shared
#'   with the Returns calendar, Seasonality, Volatility and Drawdowns tabs.
#' @param coins data frame of coins from `get_coins()`
#' @return shiny server function, with the usual `input`, `output` and `session` arguments
#' @noRd
#' @examples
#' \dontrun{
#' coins <- get_coins()
#' shiny::shinyApp(
#'   ui = app_ui(coins = coins, top_coins = get_listings()$data$name_symbol),
#'   server = app_server(coins = coins)
#' )
#' }
app_server <- function(coins) {
  result <- function(input, output, session) {
    dark_mode <- reactive(input$dark_mode)
    listings <- reactive({
      invalidateLater(refresh_minutes * 60 * 1000)
      get_listings()
    })

    history <- mod_timeseries_server(id = "timeseries", coins = coins, dark_mode = dark_mode)
    mod_top100_server(id = "top100", listings = listings)
    mod_compare_server(id = "compare", coins = coins, dark_mode = dark_mode)
    mod_treemap_server(id = "treemap", listings = listings, dark_mode = dark_mode)
    mod_returns_calendar_server(id = "returns_calendar", history = history, dark_mode = dark_mode)
    mod_seasonality_server(id = "seasonality", history = history, dark_mode = dark_mode)
    mod_volatility_server(id = "volatility", history = history, dark_mode = dark_mode)
    mod_drawdowns_server(id = "drawdowns", history = history, dark_mode = dark_mode)
    mod_about_server(id = "about", dark_mode = dark_mode)

    output$keep_alive <- renderText({
      req(input$count)
      paste("keep alive", input$count)
    })
  }
  return(result)
}
