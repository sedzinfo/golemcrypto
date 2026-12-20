# Price charts in R

The charts of the [golemcrypto
app](https://sedzinfo-golemcrypto.share.connect.posit.cloud/) are also R
functions. Each one takes the prices you download with
[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)
and returns an interactive [plotly](https://plotly.com/r/) chart. Run it
in the console and the chart opens in the RStudio Viewer or your
browser. In an R Markdown or Quarto document it appears in the page.

This article shows the price charts. [Volatility, drawdowns and
seasonality](https://sedzinfo.github.io/golemcrypto/articles/analyses.md)
shows the charts of the analyses, and [The top 100
coins](https://sedzinfo.github.io/golemcrypto/articles/market.md) shows
the market treemap and table.

## Install and load the package

``` r
install.packages("golemcrypto",
  repos = c("https://sedzinfo.r-universe.dev", "https://cloud.r-project.org")
)
```

``` r
library(golemcrypto)
```

The prices need no API key. They come from CoinMarketCap through the
crypto2 package.

## Find a coin

Coins are picked by their label, such as `"Bitcoin (BTC)"`.
[`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)
lists all active coins, and its `name_symbol` column holds the labels:

``` r
coins <- get_coins()
head(coins$name_symbol)
#> [1] "Bitcoin (BTC)"   "Litecoin (LTC)"  "Namecoin (NMC)"  "Terracoin (TRC)" "Peercoin (PPC)"  "Novacoin (NVC)"
grep("^Ethereum", coins$name_symbol, value = TRUE)
#> [1] "Ethereum (ETH)"              "Ethereum Classic (ETC)"      "Ethereum Name Service (ENS)" "EthereumPoW (ETHW)"          "EthereumFair (ETHF)"
```

## Download the prices

[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)
downloads the daily prices of one or more coins from a start date on, a
year ago by default. CoinMarketCap’s data starts on 29 April 2013:

``` r
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
tail(btc[, c("timestamp", "open", "high", "low", "close", "volume")])
#>       timestamp     open     high      low    close      volume
#> 4978 2026-12-14 47585.77 47986.39 45074.22 45696.64 23520812036
#> 4979 2026-12-15 45696.64 46050.72 43646.75 44234.40 35786480502
#> 4980 2026-12-16 44234.40 45168.18 42477.92 43988.54 30463607148
#> 4981 2026-12-17 43988.54 46440.79 43819.28 44772.53 28522569278
#> 4982 2026-12-18 44772.53 46154.25 43817.82 45702.83 25807616962
#> 4983 2026-12-19 45702.83 47420.43 45678.36 47046.84 18411575860
```

Each coin’s prices are kept on disk between R sessions. Later calls
download only the days since the last one, so they are fast.

## Candlestick chart

[`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
draws the daily open, high, low and close prices of one coin as candles,
with a line through the close and its 50- and 200-day moving averages.
The smaller charts underneath show the trading volume and the drawdown:
how far the price is below its all-time high so far.

``` r
plot_timeseries(history = btc)
```

Zoom with the range buttons (1 year, 6 months, 7 days, …) or the slider
under the chart. The Linear and Log buttons switch the axis of the
prices, and a click on a legend entry hides or shows that line.

The averages and the drawdown are calculated over the history you pass.
Pass all of it and zoom on the chart, rather than downloading a shorter
history.

Choose other moving averages with `averages`, or none with
`averages = NULL`. Leave out the drawdown chart with
`show_drawdown = FALSE`. A chart of the whole history is large, so this
one is not drawn here, to keep the page light:

``` r
plot_timeseries(history = btc, averages = c(20, 100), show_drawdown = FALSE)
```

`bollinger = TRUE` adds the Bollinger bands around the prices: the
20-day average and two standard deviations of the last 20 closes above
and below it. `show_rsi = TRUE` adds a panel under the prices with the
14-day relative strength index, from 0 to 100, with dashed lines at 30
and 70:

``` r
plot_timeseries(history = btc, bollinger = TRUE, show_rsi = TRUE)
```

With the close P_t of day t and n days, the average is

\mathrm{SMA}\_t = \frac{1}{n} \sum\_{i=0}^{n-1} P\_{t-i}

and with k standard deviations (2 by default), the bands are

\mathrm{upper}\_t = \mathrm{SMA}\_t + k \sigma_t, \quad
\mathrm{lower}\_t = \mathrm{SMA}\_t - k \sigma_t, \quad \sigma_t =
\sqrt{\frac{1}{n} \sum\_{i=0}^{n-1} \left( P\_{t-i} - \mathrm{SMA}\_t
\right)^2}

The RSI is 100 - 100 / (1 + \bar{u}\_t / \bar{d}\_t), where \bar{u}\_t
and \bar{d}\_t are the averages of the daily rises and falls, smoothed
as \bar{u}\_t = ((n - 1) \bar{u}\_{t-1} + u_t) / n with u_t = \max(P_t -
P\_{t-1}, 0), and the same for \bar{d}\_t with the falls.

[`compute_bollinger_bands()`](https://sedzinfo.github.io/golemcrypto/reference/compute_bollinger_bands.md)
and
[`compute_rsi()`](https://sedzinfo.github.io/golemcrypto/reference/compute_rsi.md)
calculate them, for your own charts or tables:

``` r
indicators <- data.frame(
  date = btc$timestamp, close = btc$close,
  compute_bollinger_bands(close = btc$close), rsi = compute_rsi(close = btc$close)
)
tail(indicators, 3)
#>            date    close   middle    upper    lower      rsi
#> 4981 2026-12-17 44772.53 49883.04 61706.42 38059.65 30.10503
#> 4982 2026-12-18 45702.83 49202.11 60320.38 38083.83 33.35821
#> 4983 2026-12-19 47046.84 48556.47 58543.14 38569.81 37.85822
```

## Compare coins

To compare several coins, download them together and pass them through
[`compute_normalized_prices()`](https://sedzinfo.github.io/golemcrypto/reference/compute_normalized_prices.md).
It starts every coin at 100 on the first date on which all of them have
data, so 150 means the price rose by half since that date. With P\_{c,t}
the close of coin c on day t and t_0 that first date:

I\_{c,t} = 100 \cdot \frac{P\_{c,t}}{P\_{c,t_0}}

``` r
history <- get_history(labels = c("Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)"))
prices <- compute_normalized_prices(history = history)
tail(prices[, c("name_symbol", "timestamp", "close", "index")])
#>       name_symbol  timestamp    close    index
#> 1090 Solana (SOL) 2026-12-14 55.79365 44.34788
#> 1091 Solana (SOL) 2026-12-15 54.86845 43.61249
#> 1092 Solana (SOL) 2026-12-16 54.15407 43.04466
#> 1093 Solana (SOL) 2026-12-17 55.98769 44.50212
#> 1094 Solana (SOL) 2026-12-18 57.69362 45.85809
#> 1095 Solana (SOL) 2026-12-19 60.28198 47.91546
plot_compare(prices = prices)
```

To see how the coins did against one of them, pass the normalized prices
to
[`compute_relative_prices()`](https://sedzinfo.github.io/golemcrypto/reference/compute_relative_prices.md)
with the `name_symbol` of that coin, the base. Each of the other lines
is then its ratio to the base, R\_{c,t} = 100 \cdot I\_{c,t} / I\_{b,t},
100 at the start: above 100 the coin did better than the base since
then, below it worse, so Ethereum relative to Bitcoin is the ETH/BTC
ratio. Tell
[`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
the base, for the title and a dashed line at 100:

``` r
plot_compare(
  prices = compute_relative_prices(prices = prices, base = "Bitcoin (BTC)"),
  base = "Bitcoin (BTC)"
)
```

## Monthly returns

[`compute_monthly_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_monthly_returns.md)
turns a coin’s prices into a matrix of returns in percent, with a row
per year and a column per month. With C_m the last close of month m, the
return is

r_m = 100 \cdot \left( \frac{C_m}{C\_{m-1}} - 1 \right)

[`plot_returns_calendar()`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md)
draws it as a heatmap, from red for falls to green for rises:

``` r
returns <- compute_monthly_returns(history = btc)
tail(returns, 3)
#>         Jan    Feb   Mar    Apr   May    Jun  Jul   Aug  Sep   Oct    Nov    Dec
#> 2024   0.75  43.72 16.56 -15.00 11.30  -7.13 3.10 -8.74 7.39 10.87  37.36  -3.13
#> 2025   9.61 -17.61 -2.16  14.12 11.07   2.39 8.05 -6.50 5.38 -3.95 -17.49  -3.19
#> 2026 -10.16 -14.79  1.85  11.83 -3.57 -20.41 7.27 25.05 6.37 -7.32 -23.12 -20.98
plot_returns_calendar(calendar = returns, label = "Bitcoin (BTC)")
```

## Dark mode

Every chart function has a `mode` argument. `mode = "dark"` uses light
text and grid lines on a transparent background, for a page with a dark
background. On this page, which is light, its text would not show, so
the code is not run here:

``` r
plot_timeseries(history = btc, mode = "dark")
```

## Save or change a chart

The charts are plotly objects, so the functions of the plotly and
htmlwidgets packages work on them. To save a chart as a web page that
opens in any browser:

``` r
chart <- plot_compare(prices = prices)
htmlwidgets::saveWidget(chart, "compare.html")
```

To change the layout, for example to add a title:

``` r
plotly::layout(chart, title = "Bitcoin, Ethereum and Solana over the last year")
```
