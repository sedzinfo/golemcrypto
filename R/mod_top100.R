##########################################################################################
# TOP 100 TAB: UI
##########################################################################################
#' @title Build the Top 100 tab
#' @description Builds the source and time of the last listings download with a button that
#'   downloads the listings as CSV, and a sortable table of the top 100 coins.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_top100_ui(id = "top100"))
mod_top100_ui <- function(id) {
  ns <- NS(id)
  result <- tagList(
    div(
      class = "d-flex align-items-center gap-3",
      helpText(textOutput(ns("updated"), inline = TRUE)),
      downloadButton(ns("csv"), "CSV", class = "btn-sm")
    ),
    DT::dataTableOutput(ns("table"))
  )
  return(result)
}
##########################################################################################
# RUN THE TOP 100 TAB
##########################################################################################
#' @title Run the Top 100 tab
#' @description Renders the time of the last listings download and the listings table, and
#'   serves the listings as CSV.
#' @details The CSV file is named like `top100-2026-10-24.csv`, with the column names of the
#'   table and the values unrounded. When the listings cannot be downloaded, the tab shows
#'   why in place of the table.
#' @param id module namespace id, a string, must match the id used in [mod_top100_ui()]
#' @param listings reactive returning the result of [get_listings()]
#' @return none; called for its side effect of registering the module server
#' @importFrom DT renderDT
#' @importFrom stats setNames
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
#' ui <- shiny::fluidPage(golemcrypto:::mod_top100_ui(id = "top100"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_top100_server(
#'     id = "top100",
#'     listings = shiny::reactive(listings)
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_top100_server <- function(id, listings) {
  result <- moduleServer(id, function(input, output, session) {
    output$updated <- renderText(generate_updated_text(time = listings()$time, problem = listings()$problem))
    output$table <- DT::renderDT({
      validate(need(listings()$data, listings()$problem))
      generate_listings_table(listings = listings()$data)
    })
    output$csv <- generate_csv_download(
      data = reactive({
        req(listings()$data)
        stats::setNames(listings()$data, gsub("USD_|percent_", "", names(listings()$data)))
      }),
      stem = "top100"
    )
  })
  return(result)
}
