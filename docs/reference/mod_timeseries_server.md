# Run the Timeseries tab

Downloads the full price history of the selected coin, renders its
candlestick chart, with the Bollinger bands and the RSI when their boxes
are ticked, and serves it as CSV.

## Usage

``` r
mod_timeseries_server(id, coins, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_timeseries_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_timeseries_ui.md)

- coins:

  data frame of coins from
  [`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

reactive returning the price history of the selected coin, from
[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
which the Returns calendar reuses

## Details

The CSV file is named like `bitcoin-btc-history-2026-10-24.csv`, with
the columns `date`, `name_symbol`, `open`, `high`, `low`, `close`,
`volume` and `market_cap`.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app;
# picking a coin downloads its prices, so it needs an internet connection
# and an API key
coins <- data.frame(
  id = 1:3,
  name = c("Bitcoin", "Ethereum", "Tether"),
  symbol = c("BTC", "ETH", "USDT"),
  name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
)
ui <- shiny::fluidPage(
  golemcrypto:::mod_timeseries_ui(id = "timeseries", coins = coins)
)
server <- function(input, output, session) {
  history <- golemcrypto:::mod_timeseries_server(
    id = "timeseries",
    coins = coins,
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
