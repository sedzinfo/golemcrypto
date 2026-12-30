# Plot the treemap of the top 100 coins

Plots each coin as a box sized by market cap and colored from red to
green by the 24h price change.

## Usage

``` r
plot_treemap(listings, mode = "light")
```

## Arguments

- listings:

  the `data` of
  [`get_listings()`](https://sedzinfo.github.io/golemcrypto/reference/get_listings.md)

- mode:

  `"light"` (the default) or `"dark"`, to suit a light or dark page

## Value

plotly object

## Details

The color limits are the 5th and 95th percentiles of the changes, so a
few outliers do not wash out the rest. Coins without 24h change are
labeled n/a and colored white.

## Examples

``` r
listings <- data.frame(
  name_symbol = c("Alpha (A)", "Beta (B)", "Gamma (C)"),
  USD_price = c(121, 25, 0.5),
  USD_volume_24h = c(1e9, 5e8, 1e6),
  USD_percent_change_24h = c(2.5, -4, 0.3),
  USD_percent_change_7d = c(10, -1, 3),
  USD_percent_change_30d = c(-5, 20, 0),
  USD_percent_change_60d = c(7, -12, 1),
  USD_percent_change_90d = c(30, -40, 2),
  USD_market_cap = c(2e12, 3e11, 1e9),
  USD_fully_diluted_market_cap = c(2.1e12, 3e11, 1e9)
)
plot_treemap(listings = listings)

{"x":{"visdat":{"19ebc2adb4bee":["function () ","plotlyVisDat"]},"cur_data":"19ebc2adb4bee","attrs":{"19ebc2adb4bee":{"ids":["root","1","2","3"],"labels":["Top 100","Alpha (A)","Beta (B)","Gamma (C)"],"parents":["","root","root","root"],"values":[2301000000000,2000000000000,300000000000,1000000000],"branchvalues":"total","marker":{"colors":[0,2.5,-4,0.29999999999999999],"colorscale":[["0","rgba(220,53,69,0.750)"],["0.5","rgba(220,53,69,0.000)"],["0.5","rgba(25,135,84,0.000)"],["1","rgba(25,135,84,0.750)"]],"cmin":-3.5699999999999994,"cmax":3.5699999999999994,"showscale":true},"text":["","2.50%","-4.00%","0.30%"],"texttemplate":"%{label}<br>%{text}","textfont":{"color":"#212529"},"hovertemplate":"%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra><\/extra>","alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"treemap"}},"layout":{"margin":{"b":40,"l":60,"t":25,"r":10},"title":"Top 100 by market cap, colored by 24h change","paper_bgcolor":"rgba(255,255,255,0)","plot_bgcolor":"rgba(255,255,255,0)","font":{"color":"#212529"},"xaxis":{"gridcolor":"rgba(0,0,0,0.1)"},"yaxis":{"gridcolor":"rgba(0,0,0,0.1)"},"hovermode":"closest","showlegend":false},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"ids":["root","1","2","3"],"labels":["Top 100","Alpha (A)","Beta (B)","Gamma (C)"],"parents":["","root","root","root"],"values":[2301000000000,2000000000000,300000000000,1000000000],"branchvalues":"total","marker":{"color":"rgba(31,119,180,1)","colors":[0,2.5,-4,0.29999999999999999],"colorscale":[["0","rgba(220,53,69,0.750)"],["0.5","rgba(220,53,69,0.000)"],["0.5","rgba(25,135,84,0.000)"],["1","rgba(25,135,84,0.750)"]],"cmin":-3.5699999999999994,"cmax":3.5699999999999994,"showscale":true,"line":{"color":"rgba(255,255,255,0)"}},"text":["","2.50%","-4.00%","0.30%"],"texttemplate":["%{label}<br>%{text}","%{label}<br>%{text}","%{label}<br>%{text}","%{label}<br>%{text}"],"textfont":{"color":"#212529"},"hovertemplate":["%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra><\/extra>","%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra><\/extra>","%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra><\/extra>","%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra><\/extra>"],"type":"treemap","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
