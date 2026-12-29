##########################################################################################
# TREEMAP TAB: UI
##########################################################################################
#' @title Build the Treemap tab
#' @description Builds the source and time of the last listings download with a button that
#'   downloads the treemap's data as CSV, and a treemap of the top 100 coins.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_treemap_ui(id = "treemap"))
mod_treemap_ui <- function(id) {
  ns <- NS(id)
  result <- tagList(
    div(
      class = "d-flex align-items-center gap-3",
      helpText(textOutput(ns("updated"), inline = TRUE)),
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
# RUN THE TREEMAP TAB
##########################################################################################
#' @title Run the Treemap tab
#' @description Renders the time of the last listings download and the treemap, and serves
#'   the top 100 coins as CSV.
#' @details The CSV file is named like `treemap-2026-10-24.csv`, with the columns
#'   `name_symbol`, `market_cap` and `change_24h`. When the listings cannot be downloaded,
#'   the tab shows why in place of the treemap.
#' @param id module namespace id, a string, must match the id used in [mod_treemap_ui()]
#' @param listings reactive returning the result of [get_listings()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @importFrom plotly renderPlotly
#' @importFrom utils head
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app
#' listings <- list(
#'   data = data.frame(
#'     name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)"),
#'     USD_price = c(65000, 3200, 1),
#'     USD_volume_24h = c(3e10, 1.5e10, 6e10),
#'     USD_volume_change_24h = c(1.5, -2, 0.3),
#'     USD_percent_change_24h = c(2.5, -4, 0),
#'     USD_percent_change_7d = c(10, -1, 0.1),
#'     USD_percent_change_30d = c(-5, 20, 0),
#'     USD_percent_change_60d = c(7, -12, 0),
#'     USD_percent_change_90d = c(30, -40, 0),
#'     USD_market_cap = c(1.3e12, 4e11, 1.1e11),
#'     USD_market_cap_dominance = c(55, 17, 5),
#'     USD_fully_diluted_market_cap = c(1.4e12, 4e11, 1.1e11),
#'     USD_last_updated = "2026-12-17T12:00:00.000Z"
#'   ),
#'   time = Sys.time(),
#'   problem = NULL
#' )
#' ui <- shiny::fluidPage(golemcrypto:::mod_treemap_ui(id = "treemap"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_treemap_server(
#'     id = "treemap",
#'     listings = shiny::reactive(listings),
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_treemap_server <- function(id, listings, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    output$updated <- renderText(generate_updated_text(time = listings()$time, problem = listings()$problem))
    output$plot <- plotly::renderPlotly({
      validate(need(listings()$data, listings()$problem))
      plot_treemap(listings = listings()$data, mode = dark_mode())
    })
    output$csv <- generate_csv_download(
      data = reactive({
        req(listings()$data)
        top <- utils::head(listings()$data, 100)
        data.frame(
          name_symbol = top$name_symbol,
          market_cap = top$USD_market_cap,
          change_24h = top$USD_percent_change_24h
        )
      }),
      stem = "treemap"
    )
  })
  return(result)
}
