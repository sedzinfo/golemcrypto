# Plot the heat map of monthly returns by year

Plots the months of each year, colored from red to green by their
return.

## Usage

``` r
plot_returns_calendar(calendar, label = NULL, mode = "light")
```

## Arguments

- calendar:

  matrix from
  [`compute_monthly_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_monthly_returns.md)

- label:

  label of the coin for the title, or `NULL` for none

- mode:

  `"light"` (the default) or `"dark"`, to suit a light or dark page

## Value

plotly object

## Details

The color limit is the 95th percentile of the absolute returns, so a few
extreme months do not wash out the rest.

## Examples

``` r
set.seed(1)
prices <- data.frame(
  name = "Alpha",
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2024-01-01") + 0:799,
  close = 100 * exp(cumsum(rnorm(800, mean = 0.001, sd = 0.02)))
)
plot_returns_calendar(
  calendar = compute_monthly_returns(history = prices),
  label = "Alpha (A)"
)

{"x":{"visdat":{"18ac065f86f66":["function () ","plotlyVisDat"]},"cur_data":"18ac065f86f66","attrs":{"18ac065f86f66":{"x":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"y":["2024","2025","2026"],"z":[[null,8.4900000000000002,9.0199999999999996,10.380000000000001,-13.779999999999999,17.190000000000001,7.5899999999999999,-8.3499999999999996,6.3499999999999996,14.59,7.7000000000000002,1.8],[3.8199999999999998,8.3499999999999996,-18.59,17.059999999999999,-8.9399999999999995,10.699999999999999,2.3799999999999999,0.98999999999999999,-3.5600000000000001,-14.32,-13.25,4.3399999999999999],[0.56999999999999995,7.7800000000000002,-2.23,null,null,null,null,null,null,null,null,null]],"zmin":-17.157500000000002,"zmax":17.157500000000002,"colorscale":[["0","rgba(220,53,69,0.750)"],["0.5","rgba(220,53,69,0.000)"],["0.5","rgba(25,135,84,0.000)"],["1","rgba(25,135,84,0.750)"]],"hovertemplate":"%{x} %{y}<br>%{z:.2f}%<extra><\/extra>","alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"heatmap"}},"layout":{"margin":{"b":40,"l":60,"t":25,"r":10},"title":"Monthly returns: Alpha (A)","xaxis":{"domain":[0,1],"automargin":true,"title":"","showgrid":false,"gridcolor":"rgba(0,0,0,0.1)"},"yaxis":{"domain":[0,1],"automargin":true,"title":"","type":"category","showgrid":false,"gridcolor":"rgba(0,0,0,0.1)"},"paper_bgcolor":"rgba(255,255,255,0)","plot_bgcolor":"rgba(255,255,255,0)","font":{"color":"#212529"},"scene":{"zaxis":{"title":[]}},"hovermode":"closest","showlegend":false,"legend":{"yanchor":"top","y":0.5}},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"colorbar":{"title":"","ticklen":2,"len":0.5,"lenmode":"fraction","y":1,"yanchor":"top"},"colorscale":[["0","rgba(220,53,69,0.750)"],["0.5","rgba(220,53,69,0.000)"],["0.5","rgba(25,135,84,0.000)"],["1","rgba(25,135,84,0.750)"]],"showscale":true,"x":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"y":["2024","2025","2026"],"z":[[null,8.4900000000000002,9.0199999999999996,10.380000000000001,-13.779999999999999,17.190000000000001,7.5899999999999999,-8.3499999999999996,6.3499999999999996,14.59,7.7000000000000002,1.8],[3.8199999999999998,8.3499999999999996,-18.59,17.059999999999999,-8.9399999999999995,10.699999999999999,2.3799999999999999,0.98999999999999999,-3.5600000000000001,-14.32,-13.25,4.3399999999999999],[0.56999999999999995,7.7800000000000002,-2.23,null,null,null,null,null,null,null,null,null]],"zmin":-17.157500000000002,"zmax":17.157500000000002,"hovertemplate":"%{x} %{y}<br>%{z:.2f}%<extra><\/extra>","type":"heatmap","xaxis":"x","yaxis":"y","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
