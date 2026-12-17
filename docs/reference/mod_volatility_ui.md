# Build the Volatility tab

Builds, for the coin selected in the Timeseries tab, a choice of the
days of the volatility window and of the recent move, a button that
downloads the daily data behind them as CSV, the volatility chart, and
under it three cards that say in words whether the volatility of the
window and the recent move are normal, and what the next days may bring.

## Usage

``` r
mod_volatility_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`tagList` of Shiny UI elements

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_volatility_ui(id = "volatility"))
#> <div class="container-fluid">
#>   <div class="fill-page">
#>     <div class="d-flex flex-wrap align-items-center gap-3 inline-controls">
#>       <span class="help-block">Coin selected in the Timeseries tab</span>
#>       <div class="d-flex align-items-center gap-2">
#>         <label for="volatility-month_days" class="form-label mb-0">Volatility over</label>
#>         <div class="form-group shiny-input-container" style="width:7rem;">
#>           <label class="control-label shiny-label-null" for="volatility-month_days" id="volatility-month_days-label"></label>
#>           <div>
#>             <select class="shiny-input-select form-control" id="volatility-month_days"><option value="7">7 days</option>
#> <option value="14">14 days</option>
#> <option value="30" selected>30 days</option>
#> <option value="60">60 days</option>
#> <option value="90">90 days</option></select>
#>           </div>
#>         </div>
#>       </div>
#>       <div class="d-flex align-items-center gap-2">
#>         <label for="volatility-recent_days" class="form-label mb-0">Recent move</label>
#>         <div class="form-group shiny-input-container" style="width:7rem;">
#>           <label class="control-label shiny-label-null" for="volatility-recent_days" id="volatility-recent_days-label"></label>
#>           <div>
#>             <select class="shiny-input-select form-control" id="volatility-recent_days"><option value="1">1 day</option>
#> <option value="2" selected>2 days</option>
#> <option value="3">3 days</option>
#> <option value="7">7 days</option></select>
#>           </div>
#>         </div>
#>       </div>
#>       <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-sm" download href="" id="volatility-csv" tabindex="-1" target="_blank">
#>         <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>         CSV
#>       </a>
#>     </div>
#>     <div data-spinner-id="spinner-c52c008f253e7a343d465635f6eac054" class="shiny-spinner-output-container shiny-spinner-hideui">
#>       <div class="load-container shiny-spinner-hidden load1">
#>         <div id="spinner-c52c008f253e7a343d465635f6eac054" class="loader">Loading...</div>
#>       </div>
#>       <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="volatility-plot" style="width:100%;height:100%;"></div>
#>     </div>
#>   </div>
#>   <div class="mt-3 mb-4">
#>     <div id="volatility-summary" class="shiny-html-output"></div>
#>   </div>
#> </div>
```
