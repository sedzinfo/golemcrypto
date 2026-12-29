##########################################################################################
# VOLATILITY TAB: UI
##########################################################################################
#' @title Build the Volatility tab
#' @description Builds, for the coin selected in the Timeseries tab, a choice of the days of
#'   the volatility window and of the recent move, a button that downloads the daily data
#'   behind them as CSV, the volatility chart, and under it three cards that say in words
#'   whether the volatility of the window and the recent move are normal, and what the next
#'   days may bring.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_volatility_ui(id = "volatility"))
mod_volatility_ui <- function(id) {
  ns <- NS(id)
  result <- tagList(
    # a column that fills the window: the controls take the height of their text and the chart
    # the rest, see styles.css; the cards follow below it
    div(
      class = "fill-page",
      div(
        class = "d-flex flex-wrap align-items-center gap-3 inline-controls",
        helpText("Coin selected in the Timeseries tab"),
        div(
          class = "d-flex align-items-center gap-2",
          tags$label(`for` = ns("month_days"), class = "form-label mb-0", "Volatility over"),
          selectInput(ns("month_days"), NULL,
            choices = c("7 days" = 7, "14 days" = 14, "30 days" = 30, "60 days" = 60, "90 days" = 90),
            selected = 30, selectize = FALSE, width = "7rem"
          )
        ),
        div(
          class = "d-flex align-items-center gap-2",
          tags$label(`for` = ns("recent_days"), class = "form-label mb-0", "Recent move"),
          selectInput(ns("recent_days"), NULL,
            choices = c("1 day" = 1, "2 days" = 2, "3 days" = 3, "7 days" = 7),
            selected = 2, selectize = FALSE, width = "7rem"
          )
        ),
        downloadButton(ns("csv"), "CSV", class = "btn-sm")
      ),
      shinycssloaders::withSpinner(
        plotly::plotlyOutput(ns("plot"), width = "100%", height = "100%")
      )
    ),
    div(class = "mt-3 mb-4", uiOutput(ns("summary")))
  )
  return(result)
}
##########################################################################################
# RUN THE VOLATILITY TAB
##########################################################################################
#' @title Run the Volatility tab
#' @description Analyzes the price history of the coin selected in the Timeseries tab with
#'   [compute_volatility_analysis()], and shows it in words and as a chart.
#' @details The days of the volatility window and of the recent move are chosen above the
#'   chart. The CSV file, named like `bitcoin-btc-volatility-2026-11-06.csv`, holds
#'   [compute_volatility_daily()]: a row per day, the days of the forecast included.
#' @param id module namespace id, a string, must match the id used in [mod_volatility_ui()]
#' @param history reactive returning the price history of the selected coin, from
#'   [mod_timeseries_server()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @importFrom bslib layout_columns breakpoints
#' @importFrom plotly renderPlotly
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2022-01-01") + 0:899,
#'   close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
#' )
#' ui <- shiny::fluidPage(golemcrypto:::mod_volatility_ui(id = "volatility"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_volatility_server(
#'     id = "volatility",
#'     history = shiny::reactive(history),
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_volatility_server <- function(id, history, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    month_days <- reactive(if (is.null(input$month_days)) 30 else as.numeric(input$month_days))
    recent_days <- reactive(if (is.null(input$recent_days)) 2 else as.numeric(input$recent_days))

    analysis <- reactive({
      validate(need(history(), "Data not available for this coin"))
      analysis <- compute_volatility_analysis(history = history(), month_days = month_days(), recent_days = recent_days())
      validate(need(analysis, "Not enough history for the volatility analysis: it needs more than a year of prices that move"))
      analysis
    })

    output$summary <- renderUI({
      text <- generate_volatility_text(analysis = analysis())
      bslib::layout_columns(
        col_widths = bslib::breakpoints(sm = 12, lg = 6, xl = 4),
        class = "mt-2",
        summary_card(part = text$month),
        summary_card(part = text$recent),
        summary_card(part = text$forecast)
      )
    })

    output$plot <- plotly::renderPlotly(plot_volatility(analysis = analysis(), mode = dark_mode()))

    output$csv <- generate_csv_download(
      data = reactive(compute_volatility_daily(analysis = analysis())),
      stem = reactive(paste0(generate_file_stem(label = analysis()$coin), "-volatility"))
    )
  })
  return(result)
}
