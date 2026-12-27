# Shrink a long plotly chart for the browser

Builds a plotly chart and drops the repeated hover text and the second
copy of its data.

## Usage

``` r
compact_traces(p)
```

## Arguments

- p:

  plotly object

## Value

the built plotly object

## Details

plotly repeats a hover template or text that is the same for every point
once per point, and keeps the attributes the chart was built from, a
second copy of its data. For the history of Bitcoin since 2013 that adds
megabytes to the page and seconds to the drawing. The chart is built,
each such hover attribute keeps its one value once, and the second copy
is dropped.

## Examples

``` r
chart <- plotly::plot_ly(
  x = 1:3,
  y = 1:3,
  type = "scatter",
  mode = "lines",
  hovertemplate = "%{y}"
)
golemcrypto:::compact_traces(p = chart)$x$data[[1]]$hovertemplate
#> [1] "%{y}"
```
