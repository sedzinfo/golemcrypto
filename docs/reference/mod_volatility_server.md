# Run the Volatility tab

Analyzes the price history of the coin selected in the Timeseries tab
with
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md),
and shows it in words and as a chart.

## Usage

``` r
mod_volatility_server(id, history, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_volatility_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_volatility_ui.md)

- history:

  reactive returning the price history of the selected coin, from
  [`mod_timeseries_server()`](https://sedzinfo.github.io/golemcrypto/reference/mod_timeseries_server.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The days of the volatility window and of the recent move are chosen
above the chart. The CSV file, named like
`bitcoin-btc-volatility-2026-11-06.csv`, holds
[`compute_volatility_daily()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_daily.md):
a row per day, the days of the forecast included.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2022-01-01") + 0:899,
  close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
)
ui <- shiny::fluidPage(golemcrypto:::mod_volatility_ui(id = "volatility"))
server <- function(input, output, session) {
  golemcrypto:::mod_volatility_server(
    id = "volatility",
    history = shiny::reactive(history),
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
