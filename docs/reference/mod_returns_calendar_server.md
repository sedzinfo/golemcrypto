# Run the Returns calendar tab

Renders the monthly returns of the coin selected in the Timeseries tab,
reusing its price history instead of downloading it again, and serves
them as CSV.

## Usage

``` r
mod_returns_calendar_server(id, history, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_returns_calendar_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_returns_calendar_ui.md)

- history:

  reactive returning the price history of the selected coin, from
  [`mod_timeseries_server()`](https://sedzinfo.github.io/golemcrypto/reference/mod_timeseries_server.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Details

The CSV file is named like `bitcoin-btc-monthly-returns-2026-10-24.csv`,
with a `year` column and one column per month.

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2022-01-01") + 0:899,
  close = 100 * exp(cumsum(c(0, stats::rnorm(n = 899, sd = 0.03))))
)
ui <- shiny::fluidPage(
  golemcrypto:::mod_returns_calendar_ui(id = "returns_calendar")
)
server <- function(input, output, session) {
  golemcrypto:::mod_returns_calendar_server(
    id = "returns_calendar",
    history = shiny::reactive(history),
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
