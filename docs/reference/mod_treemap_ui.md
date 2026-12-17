# Build the Treemap tab

Builds the source and time of the last listings download with a button
that downloads the treemap's data as CSV, and a treemap of the top 100
coins.

## Usage

``` r
mod_treemap_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`tagList` of Shiny UI elements

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_treemap_ui(id = "treemap"))
#> <div class="container-fluid">
#>   <div class="d-flex align-items-center gap-3">
#>     <span class="help-block">
#>       <span id="treemap-updated" class="shiny-text-output"></span>
#>     </span>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-sm" download href="" id="treemap-csv" tabindex="-1" target="_blank">
#>       <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>       CSV
#>     </a>
#>   </div>
#>   <div data-spinner-id="spinner-b300f02cdc6e7bab03ec2b9101b277e9" class="shiny-spinner-output-container shiny-spinner-hideui">
#>     <div class="load-container shiny-spinner-hidden load1">
#>       <div id="spinner-b300f02cdc6e7bab03ec2b9101b277e9" class="loader">Loading...</div>
#>     </div>
#>     <div style="height:400px" class="shiny-spinner-placeholder"></div>
#>     <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="treemap-plot" style="width:100%;height:calc(100vh - 130px);"></div>
#>   </div>
#> </div>
```
