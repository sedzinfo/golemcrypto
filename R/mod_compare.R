##########################################################################################
# COMPARE TAB: UI
##########################################################################################
#' @title Build the Compare tab
#' @description Builds a picker for up to 10 coins, a start date, a coin to show the others
#'   relative to, a button that downloads the normalized prices as CSV, and a chart of the
#'   coins' close prices normalized to 100.
#' @param id module namespace id, a string
#' @param coins data frame of coins from [get_coins()], whose `name_symbol` labels fill the
#'   picker
#' @param top_coins coin labels sorted by market cap; the first three that are in `coins`
#'   are selected at start
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' coins <- data.frame(
#'   id = 1:3,
#'   name = c("Bitcoin", "Ethereum", "Tether"),
#'   symbol = c("BTC", "ETH", "USDT"),
#'   name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
#' )
#' shiny::fluidPage(golemcrypto:::mod_compare_ui(
#'   id = "compare",
#'   coins = coins,
#'   top_coins = c("Bitcoin (BTC)", "Ethereum (ETH)")
#' ))
mod_compare_ui <- function(id, coins, top_coins) {
  ns <- NS(id)
  result <- tagList(
    div(
      class = "d-flex flex-wrap align-items-end gap-3",
      shinyWidgets::pickerInput(ns("coins"),
        label = "Coins",
        choices = unique(coins$name_symbol),
        selected = utils::head(intersect(top_coins, coins$name_symbol), 3),
        multiple = TRUE,
        options = list(`live-search` = TRUE, `max-options` = 10, style = "border bg-body text-body")
      ),
      dateInput(ns("start"), label = "Start date", value = Sys.Date() - 365, max = Sys.Date() - 1),
      # filled with the selected coins by the server
      selectInput(ns("base"), label = "Relative to", choices = c("None" = ""), selectize = FALSE, width = "14rem"),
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
# RUN THE COMPARE TAB
##########################################################################################
#' @title Run the Compare tab
#' @description Downloads the price history of the selected coins from the start date,
#'   renders their close prices normalized to 100, and serves them as a CSV file.
#' @details The CSV file is named like `compare-2026-10-24.csv`, with the columns `date`,
#'   `name_symbol`, `close` and `index`. The download waits until the selection has not
#'   changed for 1.5 seconds, instead of starting on every click in the picker. With a coin
#'   picked under "Relative to", the chart shows the others relative to it with
#'   [compute_relative_prices()], and the CSV file, named like
#'   `compare-vs-bitcoin-btc-2026-10-24.csv`, adds `base` and `relative`.
#' @param id module namespace id, a string, must match the id used in [mod_compare_ui()]
#' @param coins data frame of coins from [get_coins()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @importFrom plotly renderPlotly
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app;
#' # picking coins downloads their prices, so it needs an internet connection
#' # and an API key
#' coins <- data.frame(
#'   id = 1:3,
#'   name = c("Bitcoin", "Ethereum", "Tether"),
#'   symbol = c("BTC", "ETH", "USDT"),
#'   name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
#' )
#' ui <- shiny::fluidPage(golemcrypto:::mod_compare_ui(
#'   id = "compare",
#'   coins = coins,
#'   top_coins = c("Bitcoin (BTC)", "Ethereum (ETH)")
#' ))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_compare_server(
#'     id = "compare",
#'     coins = coins,
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_compare_server <- function(id, coins, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    selected <- debounce(reactive(input$coins), 1500)
    history <- reactive({
      req(selected(), input$start)
      get_history(labels = selected(), start_date = input$start, coins = coins)
    })
    prices <- reactive({
      validate(need(history(), "Data not available for the selected coins"))
      compute_normalized_prices(history = history())
    })

    # the base can be any selected coin; it stays picked while it is selected
    observeEvent(selected(), ignoreNULL = FALSE, {
      keep <- if (isTRUE(input$base %in% selected())) input$base else ""
      updateSelectInput(session, "base", choices = c("None" = "", selected()), selected = keep)
    })
    base <- reactive({
      base <- input$base
      if (is.null(base) || !nzchar(base) || !base %in% selected()) NULL else base
    })
    relative <- reactive({
      req(base())
      validate(need(base() %in% prices()$name_symbol, paste("No prices of", base(), "to compare with")))
      validate(need(length(unique(prices()$name_symbol)) >= 2, "Select another coin to compare with the base"))
      compute_relative_prices(prices = prices(), base = base())
    })

    output$plot <- plotly::renderPlotly({
      if (is.null(base())) {
        plot_compare(prices = prices(), mode = dark_mode())
      } else {
        plot_compare(prices = relative(), mode = dark_mode(), base = base())
      }
    })

    output$csv <- generate_csv_download(
      data = reactive({
        rows <- if (is.null(base())) prices() else relative()
        csv <- data.frame(
          date = rows$timestamp,
          name_symbol = rows$name_symbol,
          close = rows$close,
          index = if (is.null(base())) rows$index else rows$index * rows$base_index / 100
        )
        if (!is.null(base())) {
          csv$base <- rows$base
          csv$relative <- rows$index
        }
        csv
      }),
      stem = function() paste0("compare", if (!is.null(base())) paste0("-vs-", generate_file_stem(label = base())))
    )
  })
  return(result)
}
