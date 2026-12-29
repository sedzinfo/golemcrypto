##########################################################################################
# DRAWDOWNS TAB: UI
##########################################################################################
#' @title Build the Drawdowns tab
#' @description Builds, for the coin selected in the Timeseries tab, a choice of the
#'   smallest fall to list, a button that downloads the falls as CSV, the drawdown chart,
#'   the table of the falls, and under it two cards that say in words how far the coin is
#'   below its all-time high and how that compares with its earlier falls.
#' @param id module namespace id, a string
#' @return `tagList` of Shiny UI elements
#' @keywords internal
#' @examples
#' shiny::fluidPage(golemcrypto:::mod_drawdowns_ui(id = "drawdowns"))
mod_drawdowns_ui <- function(id) {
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
          tags$label(`for` = ns("min_depth"), class = "form-label mb-0", "Falls of"),
          selectInput(ns("min_depth"), NULL,
            choices = c("10% or more" = 10, "20% or more" = 20, "30% or more" = 30, "40% or more" = 40, "50% or more" = 50),
            selected = 20, selectize = FALSE, width = "9rem"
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
# RUN THE DRAWDOWNS TAB
##########################################################################################
#' @title Run the Drawdowns tab
#' @description Analyzes the falls of the coin selected in the Timeseries tab from its
#'   all-time high with [compute_drawdown_analysis()], and shows them in words, as a chart and as a
#'   table.
#' @details The CSV file, named like `bitcoin-btc-drawdowns-2026-11-06.csv`, holds
#'   [compute_drawdown_falls()]: a row per fall of the chosen size.
#' @param id module namespace id, a string, must match the id used in [mod_drawdowns_ui()]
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
#' ui <- shiny::fluidPage(golemcrypto:::mod_drawdowns_ui(id = "drawdowns"))
#' server <- function(input, output, session) {
#'   golemcrypto:::mod_drawdowns_server(
#'     id = "drawdowns",
#'     history = shiny::reactive(history),
#'     dark_mode = shiny::reactive("light")
#'   )
#' }
#' shiny::shinyApp(ui = ui, server = server)
mod_drawdowns_server <- function(id, history, dark_mode) {
  result <- moduleServer(id, function(input, output, session) {
    min_depth <- reactive(if (is.null(input$min_depth)) 20 else as.numeric(input$min_depth))

    analysis <- reactive({
      validate(need(history(), "Data not available for this coin"))
      analysis <- compute_drawdown_analysis(history = history(), min_depth = min_depth())
      validate(need(analysis, "Not enough history: the falls need at least two days of prices"))
      analysis
    })

    output$summary <- renderUI({
      text <- generate_drawdown_text(analysis = analysis())
      bslib::layout_columns(
        col_widths = bslib::breakpoints(sm = 12, lg = 6),
        class = "mt-2",
        summary_card(part = text$now),
        summary_card(part = text$history)
      )
    })

    output$plot <- plotly::renderPlotly(plot_drawdowns(analysis = analysis(), mode = dark_mode()))

    output$table <- DT::renderDT(generate_drawdown_table(analysis = analysis()))

    output$csv <- generate_csv_download(
      data = reactive(compute_drawdown_falls(analysis = analysis())),
      stem = reactive(paste0(generate_file_stem(label = analysis()$coin), "-drawdowns"))
    )
  })
  return(result)
}
