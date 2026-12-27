# Build the Compare tab

Builds a picker for up to 10 coins, a start date, a coin to show the
others relative to, a button that downloads the normalized prices as
CSV, and a chart of the coins' close prices normalized to 100.

## Usage

``` r
mod_compare_ui(id, coins, top_coins)
```

## Arguments

- id:

  module namespace id, a string

- coins:

  data frame of coins from
  [`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md),
  whose `name_symbol` labels fill the picker

- top_coins:

  coin labels sorted by market cap; the first three that are in `coins`
  are selected at start

## Value

`tagList` of Shiny UI elements

## Examples

``` r
coins <- data.frame(
  id = 1:3,
  name = c("Bitcoin", "Ethereum", "Tether"),
  symbol = c("BTC", "ETH", "USDT"),
  name_symbol = c("Bitcoin (BTC)", "Ethereum (ETH)", "Tether (USDT)")
)
shiny::fluidPage(golemcrypto:::mod_compare_ui(
  id = "compare",
  coins = coins,
  top_coins = c("Bitcoin (BTC)", "Ethereum (ETH)")
))
#> <div class="container-fluid">
#>   <div class="d-flex flex-wrap align-items-end gap-3">
#>     <div class="form-group shiny-input-container sw-picker-input">
#>       <label class="control-label" id="compare-coins-label" for="compare-coins">Coins</label>
#>       <select data-live-search="true" data-max-options="10" data-style="border bg-body text-body" data-state-input="true" id="compare-coins" class="selectpicker form-control" autocomplete="off" multiple="multiple"><option value="Bitcoin (BTC)" selected>Bitcoin (BTC)</option>
#> <option value="Ethereum (ETH)" selected>Ethereum (ETH)</option>
#> <option value="Tether (USDT)">Tether (USDT)</option></select>
#>     </div>
#>     <div id="compare-start" class="shiny-date-input form-group shiny-input-container">
#>       <label class="control-label" id="compare-start-label" for="compare-start">Start date</label>
#>       <input type="text" class="form-control" aria-labelledby="compare-start-label" title="Date format: yyyy-mm-dd" data-date-language="en" data-date-week-start="0" data-date-format="yyyy-mm-dd" data-date-start-view="month" data-max-date="2026-12-26" data-initial-date="2025-12-27" data-date-autoclose="true" data-date-days-of-week-disabled="null"/>
#>     </div>
#>     <div class="form-group shiny-input-container" style="width:14rem;">
#>       <label class="control-label" id="compare-base-label" for="compare-base">Relative to</label>
#>       <div>
#>         <select class="shiny-input-select form-control" id="compare-base"><option value="" selected>None</option></select>
#>       </div>
#>     </div>
#>     <div class="mb-3">
#>       <a aria-disabled="true" class="btn btn-default shiny-download-link disabled" download href="" id="compare-csv" tabindex="-1" target="_blank">
#>         <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>         CSV
#>       </a>
#>     </div>
#>   </div>
#>   <div data-spinner-id="spinner-a86463b308452a3bd6bef40a14c3c7eb" class="shiny-spinner-output-container shiny-spinner-hideui">
#>     <div class="load-container shiny-spinner-hidden load1">
#>       <div id="spinner-a86463b308452a3bd6bef40a14c3c7eb" class="loader">Loading...</div>
#>     </div>
#>     <div style="height:400px" class="shiny-spinner-placeholder"></div>
#>     <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="compare-plot" style="width:100%;height:calc(100vh - 170px);"></div>
#>   </div>
#> </div>
```
