# Build the Seasonality tab

Builds, for the coin selected in the Timeseries tab, a choice of the
returns to compare, a button that downloads the numbers as CSV, the
seasonality chart, the table of the groups, and under it two cards that
name the best and the worst group and say whether the differences could
be chance.

## Usage

``` r
mod_seasonality_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`tagList` of Shiny UI elements

## Details

The returns to compare are days by day of the week, weeks by week of the
year, months by month or years by year of the halving cycle, or a
calendar effect against the rest: the turn of the month, the Santa rally
or Sell in May.

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_seasonality_ui(id = "seasonality"))
#> <div class="container-fluid">
#>   <div class="fill-page two-panels">
#>     <div class="d-flex flex-wrap align-items-center gap-3 inline-controls">
#>       <span class="help-block">Coin selected in the Timeseries tab</span>
#>       <div class="d-flex align-items-center gap-2">
#>         <label for="seasonality-period" class="form-label mb-0">Returns of</label>
#>         <div class="form-group shiny-input-container" style="width:17rem;">
#>           <label class="control-label shiny-label-null" for="seasonality-period" id="seasonality-period-label"></label>
#>           <div>
#>             <select class="shiny-input-select form-control" id="seasonality-period"><optgroup label="Grouped">
#> <option value="day">days, by day of the week</option>
#> <option value="week">weeks, by week of the year</option>
#> <option value="month" selected>months, by month</option>
#> <option value="year">years, by halving cycle</option>
#> </optgroup>
#> <optgroup label="Calendar effects">
#> <option value="turn">days, turn of the month</option>
#> <option value="santa">days, Santa rally</option>
#> <option value="half">half-years, Sell in May</option>
#> </optgroup></select>
#>           </div>
#>         </div>
#>       </div>
#>       <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-sm" download href="" id="seasonality-csv" tabindex="-1" target="_blank">
#>         <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>         CSV
#>       </a>
#>     </div>
#>     <div data-spinner-id="spinner-8322d15894bf0557f380730c5fda73e1" class="shiny-spinner-output-container shiny-spinner-hideui">
#>       <div class="load-container shiny-spinner-hidden load1">
#>         <div id="spinner-8322d15894bf0557f380730c5fda73e1" class="loader">Loading...</div>
#>       </div>
#>       <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="seasonality-plot" style="width:100%;height:100%;"></div>
#>     </div>
#>   </div>
#>   <div class="mt-3">
#>     <div class="datatables html-widget html-widget-output shiny-report-size html-fill-item" id="seasonality-table" style="width:100%;height:auto;"></div>
#>   </div>
#>   <div class="mt-3 mb-4">
#>     <div id="seasonality-summary" class="shiny-html-output"></div>
#>   </div>
#> </div>
```
