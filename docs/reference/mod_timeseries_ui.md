# Build the Timeseries tab

Builds a coin picker with live search, boxes that add the Bollinger
bands and the RSI, a button that downloads the coin's daily prices as
CSV, and a candlestick chart of those prices, with the trading volume
underneath.

## Usage

``` r
mod_timeseries_ui(id, coins)
```

## Arguments

- id:

  module namespace id, a string

- coins:

  data frame of coins from
  [`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md),
  whose `name_symbol` labels fill the picker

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
shiny::fluidPage(
  golemcrypto:::mod_timeseries_ui(id = "timeseries", coins = coins)
)
#> <div class="container-fluid">
#>   <div class="d-flex flex-wrap align-items-end gap-3">
#>     <div class="form-group shiny-input-container sw-picker-input">
#>       <label class="control-label" id="timeseries-coin-label" for="timeseries-coin">Live search</label>
#>       <select data-live-search="true" data-style="border bg-body text-body" data-state-input="true" id="timeseries-coin" class="selectpicker form-control" autocomplete="off"><option value="Bitcoin (BTC)">Bitcoin (BTC)</option>
#> <option value="Ethereum (ETH)">Ethereum (ETH)</option>
#> <option value="Tether (USDT)">Tether (USDT)</option></select>
#>     </div>
#>     <div id="timeseries-indicators" class="form-group shiny-input-checkboxgroup shiny-input-container shiny-input-container-inline" role="group" aria-labelledby="timeseries-indicators-label">
#>       <label class="control-label" id="timeseries-indicators-label" for="timeseries-indicators">Indicators</label>
#>       <div class="shiny-options-group">
#>         <label class="checkbox-inline">
#>           <input type="checkbox" name="timeseries-indicators" value="bollinger"/>
#>           <span>Bollinger bands</span>
#>         </label>
#>         <label class="checkbox-inline">
#>           <input type="checkbox" name="timeseries-indicators" value="rsi"/>
#>           <span>RSI</span>
#>         </label>
#>       </div>
#>     </div>
#>     <div class="mb-3">
#>       <a aria-disabled="true" class="btn btn-default shiny-download-link disabled" download href="" id="timeseries-csv" tabindex="-1" target="_blank">
#>         <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>         CSV
#>       </a>
#>     </div>
#>   </div>
#>   <div data-spinner-id="spinner-8a2fbeb5b990fb1eb4643877b0031db7" class="shiny-spinner-output-container shiny-spinner-hideui">
#>     <div class="load-container shiny-spinner-hidden load1">
#>       <div id="spinner-8a2fbeb5b990fb1eb4643877b0031db7" class="loader">Loading...</div>
#>     </div>
#>     <div style="height:400px" class="shiny-spinner-placeholder"></div>
#>     <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="timeseries-plot" style="width:100%;height:calc(100vh - 170px);"></div>
#>   </div>
#> </div>
```
