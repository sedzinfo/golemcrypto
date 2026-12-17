# Run the Drawdowns tab

Analyzes the falls of the coin selected in the Timeseries tab from its
all-time high with
[`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md),
and shows them in words, as a chart and as a table.

## Usage

``` r
mod_drawdowns_server(id, history, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_drawdowns_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_drawdowns_ui.md)

- history:

  reactive returning the price history of the selected coin, from
  [`mod_timeseries_server()`](https://sedzinfo.github.io/golemcrypto/reference/mod_timeseries_server.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The CSV file, named like `bitcoin-btc-drawdowns-2026-11-06.csv`, holds
[`compute_drawdown_falls()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_falls.md):
a row per fall of the chosen size.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2022-01-01") + 0:899,
  close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
)
ui <- shiny::fluidPage(golemcrypto:::mod_drawdowns_ui(id = "drawdowns"))
server <- function(input, output, session) {
  golemcrypto:::mod_drawdowns_server(
    id = "drawdowns",
    history = shiny::reactive(history),
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
