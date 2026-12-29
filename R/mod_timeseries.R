##########################################################################################
# TIMESERIES TAB: UI
##########################################################################################
#' @title Build the Timeseries tab
#' @description Builds a coin picker with live search, boxes that add the Bollinger bands
#'   and the RSI, a button that downloads the coin's daily prices as CSV, and a candlestick
#'   chart of those prices, with the trading volume underneath.
#' @param id module namespace id, a string
#' @param coins data frame of coins from [get_coins()], whose `name_symbol` labels fill the
#'   picker
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' coins <- data.frame(
#'   id = 1:3,
#'   name = c("Bitcoin", "Ethereum", "Tether"),
#'   symbol = c("BTC", "ETH", "USDT"),
#'   name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
#' )
#' shiny::fluidPage(
#'   golemcrypto:::mod_timeseries_ui(id = "timeseries", coins = coins)
#' )
mod_timeseries_ui <- function(id, coins) {
  ns <- NS(id)
  result <- tagList(
    div(
      class = "d-flex flex-wrap align-items-end gap-3",
      shinyWidgets::pickerInput(ns("coin"),
        label = "Live search",
        choices = unique(coins$name_symbol),
        # the page's own colors follow the light/dark mode, the default light button stays white
        options = list(`live-search` = TRUE, style = "border bg-body text-body")
      ),
      checkboxGroupInput(ns("indicators"),
        label = "Indicators", inline = TRUE,
        choices = c("Bollinger bands" = "bollinger", "RSI" = "rsi")
      ),
      div(class = "mb-3", downloadButton(ns("csv"), "CSV"))
    ),
    shinycssloaders::withSpinner(
      # the rest of the window below the controls, with a minimum in styles.css
      plotly::plotlyOutput(ns("plot"), width = "100%", height = "calc(100vh - 170px)")
    )
  )
  return(result)
}
##########################################################################################
# RUN THE TIMESERIES TAB
##########################################################################################
#' @title Run the Timeseries tab
#' @description Downloads the full price history of the selected coin, renders its
#'   candlestick chart, with the Bollinger bands and the RSI when their boxes are ticked,
#'   and serves it as CSV.
#' @details The CSV file is named like `bitcoin-btc-history-2026-10-24.csv`, with the
#'   columns `date`, `name_symbol`, `open`, `high`, `low`, `close`, `volume` and
#'   `market_cap`.
#' @param id module namespace id, a string, must match the id used in [mod_timeseries_ui()]
#' @param coins data frame of coins from [get_coins()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return reactive returning the price history of the selected coin, from [get_history()],
#'   which the Returns calendar reuses
#' @importFrom plotly renderPlotly
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app;
#' # picking a coin downloads its prices, so it needs an internet connection
#' # and an API key
#' coins <- data.frame(
#'   id = 1:3,
#'   name = c("Bitcoin", "Ethereum", "Tether"),
#'   symbol = c("BTC", "ETH", "USDT"),
#'   name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
#' )
#' ui <- shiny::fluidPage(
#'   golemcrypto:::mod_timeseries_ui(id = "timeseries", coins = coins)
#' )
#' server <- function(input, output, session) {
#'   history <- golemcrypto:::mod_timeseries_server(
#'     id = "timeseries",
#'     coins = coins,
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_timeseries_server <- function(id, coins, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    # downloads live in reactives, so toggling dark mode re-draws without re-downloading;
    # CoinMarketCap's history starts on 2013-04-29, an earlier date only adds a warning
    history <- reactive(get_history(labels = input$coin, start_date = as.Date("2013-04-29"), coins = coins))

    output$plot <- plotly::renderPlotly({
      validate(need(history(), "Data not available for this coin"))
      plot_timeseries(
        history = history(), mode = dark_mode(),
        bollinger = "bollinger" %in% input$indicators, show_rsi = "rsi" %in% input$indicators
      )
    })

    output$csv <- generate_csv_download(
      data = reactive({
        req(history())
        columns <- intersect(c("name_symbol", "open", "high", "low", "close", "volume", "market_cap"), names(history()))
        data.frame(date = history()$timestamp, history()[columns])
      }),
      stem = reactive({
        req(history())
        paste0(generate_file_stem(label = unique(history()$name_symbol)), "-history")
      })
    )

    history
  })
  return(result)
}
