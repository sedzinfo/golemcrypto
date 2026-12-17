# Build the Drawdowns tab

Builds, for the coin selected in the Timeseries tab, a choice of the
smallest fall to list, a button that downloads the falls as CSV, the
drawdown chart, the table of the falls, and under it two cards that say
in words how far the coin is below its all-time high and how that
compares with its earlier falls.

## Usage

``` r
mod_drawdowns_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`tagList` of Shiny UI elements

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_drawdowns_ui(id = "drawdowns"))
#> <div class="container-fluid">
#>   <div class="fill-page two-panels">
#>     <div class="d-flex flex-wrap align-items-center gap-3 inline-controls">
#>       <span class="help-block">Coin selected in the Timeseries tab</span>
#>       <div class="d-flex align-items-center gap-2">
#>         <label for="drawdowns-min_depth" class="form-label mb-0">Falls of</label>
#>         <div class="form-group shiny-input-container" style="width:9rem;">
#>           <label class="control-label shiny-label-null" for="drawdowns-min_depth" id="drawdowns-min_depth-label"></label>
#>           <div>
#>             <select class="shiny-input-select form-control" id="drawdowns-min_depth"><option value="10">10% or more</option>
#> <option value="20" selected>20% or more</option>
#> <option value="30">30% or more</option>
#> <option value="40">40% or more</option>
#> <option value="50">50% or more</option></select>
#>           </div>
#>         </div>
#>       </div>
#>       <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-sm" download href="" id="drawdowns-csv" tabindex="-1" target="_blank">
#>         <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>         CSV
#>       </a>
#>     </div>
#>     <div data-spinner-id="spinner-f6e19d4c8d17ea22a718c1e8144f5349" class="shiny-spinner-output-container shiny-spinner-hideui">
#>       <div class="load-container shiny-spinner-hidden load1">
#>         <div id="spinner-f6e19d4c8d17ea22a718c1e8144f5349" class="loader">Loading...</div>
#>       </div>
#>       <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="drawdowns-plot" style="width:100%;height:100%;"></div>
#>     </div>
#>   </div>
#>   <div class="mt-3">
#>     <div class="datatables html-widget html-widget-output shiny-report-size html-fill-item" id="drawdowns-table" style="width:100%;height:auto;"></div>
#>   </div>
#>   <div class="mt-3 mb-4">
#>     <div id="drawdowns-summary" class="shiny-html-output"></div>
#>   </div>
#> </div>
```
