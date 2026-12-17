# Run the Seasonality tab

Analyzes the returns of the coin selected in the Timeseries tab with
[`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md),
and shows them in words, as a chart and as a table.

## Usage

``` r
mod_seasonality_server(id, history, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_seasonality_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_seasonality_ui.md)

- history:

  reactive returning the price history of the selected coin, from
  [`mod_timeseries_server()`](https://sedzinfo.github.io/golemcrypto/reference/mod_timeseries_server.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The returns are grouped by day of the week, week of the year, month or
year of the halving cycle, or by a calendar effect. The CSV file, named
like `bitcoin-btc-seasonality-month-2026-11-07.csv`, holds
[`compute_seasonality_groups()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_groups.md):
a row per group.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2022-01-01") + 0:899,
  close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
)
ui <- shiny::fluidPage(golemcrypto:::mod_seasonality_ui(id = "seasonality"))
server <- function(input, output, session) {
  golemcrypto:::mod_seasonality_server(
    id = "seasonality",
    history = shiny::reactive(history),
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
