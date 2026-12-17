# Run the Treemap tab

Renders the time of the last listings download and the treemap, and
serves the top 100 coins as CSV.

## Usage

``` r
mod_treemap_server(id, listings, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_treemap_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_treemap_ui.md)

- listings:

  reactive returning the result of
  [`get_listings()`](https://sedzinfo.github.io/golemcrypto/reference/get_listings.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The CSV file is named like `treemap-2026-10-24.csv`, with the columns
`name_symbol`, `market_cap` and `change_24h`. When the listings cannot
be downloaded, the tab shows why in place of the treemap.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
listings <- list(
  data = data.frame(
    name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)"),
    USD_price = c(65000, 3200, 1),
    USD_volume_24h = c(3e10, 1.5e10, 6e10),
    USD_volume_change_24h = c(1.5, -2, 0.3),
    USD_percent_change_24h = c(2.5, -4, 0),
    USD_percent_change_7d = c(10, -1, 0.1),
    USD_percent_change_30d = c(-5, 20, 0),
    USD_percent_change_60d = c(7, -12, 0),
    USD_percent_change_90d = c(30, -40, 0),
    USD_market_cap = c(1.3e12, 4e11, 1.1e11),
    USD_market_cap_dominance = c(55, 17, 5),
    USD_fully_diluted_market_cap = c(1.4e12, 4e11, 1.1e11),
    USD_last_updated = "2026-12-17T12:00:00.000Z"
  ),
  time = Sys.time(),
  problem = NULL
)
ui <- shiny::fluidPage(golemcrypto:::mod_treemap_ui(id = "treemap"))
server <- function(input, output, session) {
  golemcrypto:::mod_treemap_server(
    id = "treemap",
    listings = shiny::reactive(listings),
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
