# Build the Top 100 tab

Builds the source and time of the last listings download with a button
that downloads the listings as CSV, and a sortable table of the top 100
coins.

## Usage

``` r
mod_top100_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`tagList` of Shiny UI elements

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_top100_ui(id = "top100"))
#> <div class="container-fluid">
#>   <div class="d-flex align-items-center gap-3">
#>     <span class="help-block">
#>       <span id="top100-updated" class="shiny-text-output"></span>
#>     </span>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-sm" download href="" id="top100-csv" tabindex="-1" target="_blank">
#>       <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>       CSV
#>     </a>
#>   </div>
#>   <div class="datatables html-widget html-widget-output shiny-report-size html-fill-item" id="top100-table" style="width:100%;height:auto;"></div>
#> </div>
```
