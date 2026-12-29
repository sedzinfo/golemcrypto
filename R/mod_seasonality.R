##########################################################################################
# SEASONALITY TAB: UI
##########################################################################################
#' @title Build the Seasonality tab
#' @description Builds, for the coin selected in the Timeseries tab, a choice of the returns
#'   to compare, a button that downloads the numbers as CSV, the seasonality chart, the table
#'   of the groups, and under it two cards that name the best and the worst group and say
#'   whether the differences could be chance.
#' @details The returns to compare are days by day of the week, weeks by week of the year,
#'   months by month or years by year of the halving cycle, or a calendar effect against the
#'   rest: the turn of the month, the Santa rally or Sell in May.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_seasonality_ui(id = "seasonality"))
mod_seasonality_ui <- function(id) {
  ns <- NS(id)
  result <- tagList(
    # the chart fills the window, as in the Volatility tab, and the table and the cards follow
    div(
      class = "fill-page two-panels",
      div(
        class = "d-flex flex-wrap align-items-center gap-3 inline-controls",
        helpText("Coin selected in the Timeseries tab"),
        div(
          class = "d-flex align-items-center gap-2",
          tags$label(`for` = ns("period"), class = "form-label mb-0", "Returns of"),
          selectInput(ns("period"), NULL,
            choices = list(
              "Grouped" = c(
                "days, by day of the week" = "day",
                "weeks, by week of the year" = "week",
                "months, by month" = "month",
                "years, by halving cycle" = "year"
              ),
              "Calendar effects" = c(
                "days, turn of the month" = "turn",
                "days, Santa rally" = "santa",
                "half-years, Sell in May" = "half"
              )
            ),
            selected = "month", selectize = FALSE, width = "17rem"
          )
        ),
        downloadButton(ns("csv"), "CSV", class = "btn-sm")
      ),
      shinycssloaders::withSpinner(
        plotly::plotlyOutput(ns("plot"), width = "100%", height = "100%")
      )
    ),
    div(class = "mt-3", DT::DTOutput(ns("table"))),
    div(class = "mt-3 mb-4", uiOutput(ns("summary")))
  )
  return(result)
}
##########################################################################################
# RUN THE SEASONALITY TAB
##########################################################################################
#' @title Run the Seasonality tab
#' @description Analyzes the returns of the coin selected in the Timeseries tab with
#'   [compute_seasonality_analysis()], and shows them in words, as a chart and as a table.
#' @details The returns are grouped by day of the week, week of the year, month or year of
#'   the halving cycle, or by a calendar effect. The CSV file, named like
#'   `bitcoin-btc-seasonality-month-2026-11-07.csv`, holds [compute_seasonality_groups()]: a row per
#'   group.
#' @param id module namespace id, a string, must match the id used in
#'   [mod_seasonality_ui()]
#' @param history reactive returning the price history of the selected coin, from
#'   [mod_timeseries_server()]
#' @param dark_mode reactive returning `"light"` or `"dark"`, the mode of the app
#' @return none; called for its side effect of registering the module server
#' @importFrom bslib layout_columns breakpoints
#' @importFrom plotly renderPlotly
#' @importFrom DT renderDT
#' @keywords internal
#' @examplesIf interactive()
#' # the module on a page of its own, without the styles of the app
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2022-01-01") + 0:899,
#'   close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
#' )
#' ui <- shiny::fluidPage(golemcrypto:::mod_seasonality_ui(id = "seasonality"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_seasonality_server(
#'     id = "seasonality",
#'     history = shiny::reactive(history),
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_seasonality_server <- function(id, history, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    period <- reactive(if (is.null(input$period)) "month" else input$period)

    analysis <- reactive({
      validate(need(history(), "Data not available for this coin"))
      analysis <- compute_seasonality_analysis(history = history(), period = period())
      units <- seasonality_periods[[period()]]$units
      validate(need(analysis, paste0("Not enough history: the returns need at least two complete ", units, " in a row")))
      analysis
    })

    output$summary <- renderUI({
      text <- generate_seasonality_text(analysis = analysis())
      bslib::layout_columns(
        col_widths = bslib::breakpoints(sm = 12, lg = 6),
        class = "mt-2",
        summary_card(part = text$groups),
        summary_card(part = text$chance)
      )
    })

    output$plot <- plotly::renderPlotly(plot_seasonality(analysis = analysis(), mode = dark_mode()))

    output$table <- DT::renderDT(generate_seasonality_table(analysis = analysis()))

    output$csv <- generate_csv_download(
      data = reactive(compute_seasonality_groups(analysis = analysis())),
      stem = reactive(paste0(generate_file_stem(label = analysis()$coin), "-seasonality-", analysis()$period))
    )
  })
  return(result)
}
