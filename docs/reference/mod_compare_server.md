# Run the Compare tab

Downloads the price history of the selected coins from the start date,
renders their close prices normalized to 100, and serves them as a CSV
file.

## Usage

``` r
mod_compare_server(id, coins, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_compare_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_compare_ui.md)

- coins:

  data frame of coins from
  [`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The CSV file is named like `compare-2026-10-24.csv`, with the columns
`date`, `name_symbol`, `close` and `index`. The download waits until the
selection has not changed for 1.5 seconds, instead of starting on every
click in the picker. With a coin picked under "Relative to", the chart
shows the others relative to it with
[`compute_relative_prices()`](https://sedzinfo.github.io/golemcrypto/reference/compute_relative_prices.md),
and the CSV file, named like `compare-vs-bitcoin-btc-2026-10-24.csv`,
adds `base` and `relative`.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app;
# picking coins downloads their prices, so it needs an internet connection
# and an API key
coins <- data.frame(
  id = 1:3,
  name = c("Bitcoin", "Ethereum", "Tether"),
  symbol = c("BTC", "ETH", "USDT"),
  name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
)
ui <- shiny::fluidPage(golemcrypto:::mod_compare_ui(
  id = "compare",
  coins = coins,
  top_coins = c("Bitcoin (BTC)", "Ethereum (ETH)")
))
server <- function(input, output, session) {
  golemcrypto:::mod_compare_server(
    id = "compare",
    coins = coins,
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
