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
#> 4972 2026-12-08 47403.43 48131.64 46182.97 47297.52 27815064233
#> 4973 2026-12-09 47297.52 51023.45 46805.16 50420.13 38810752320
#> 4974 2026-12-10 50420.13 50432.03 46658.89 46876.63 30962856740
#> 4975 2026-12-11 46876.63 47395.78 45646.02 46930.44 25486876649
#> 4976 2026-12-12 46930.44 48234.84 46915.12 47602.06 16254288523
#> 4977 2026-12-13 47602.06 48661.10 47433.18 47585.77 15309304138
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

[`bollinger_bands()`](https://sedzinfo.github.io/golemcrypto/reference/bollinger_bands.md)
and [`rsi()`](https://sedzinfo.github.io/golemcrypto/reference/rsi.md)
calculate them, for your own charts or tables:

``` r

indicators <- data.frame(
  date = btc$timestamp, close = btc$close,
  bollinger_bands(close = btc$close), rsi = rsi(close = btc$close)
)
tail(indicators, 3)
#>            date    close   middle    upper    lower      rsi
#> 4975 2026-12-11 46930.44 54332.03 67428.49 41235.58 30.32178
#> 4976 2026-12-12 47602.06 53654.04 66669.71 40638.37 32.25339
#> 4977 2026-12-13 47585.77 52972.78 65759.28 40186.29 32.23005
```

## Compare coins

To compare several coins, download them together and pass them through
[`normalize_prices()`](https://sedzinfo.github.io/golemcrypto/reference/normalize_prices.md).
It starts every coin at 100 on the first date on which all of them have
data, so 150 means the price rose by half since that date:

``` r

history <- get_history(labels = c("Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)"))
prices <- normalize_prices(history = history)
tail(prices[, c("name_symbol", "timestamp", "close", "index")])
#>       name_symbol  timestamp    close    index
#> 1090 Solana (SOL) 2026-12-08 59.65034 46.06877
#> 1091 Solana (SOL) 2026-12-09 62.38412 48.18010
#> 1092 Solana (SOL) 2026-12-10 57.87916 44.70086
#> 1093 Solana (SOL) 2026-12-11 57.27343 44.23305
#> 1094 Solana (SOL) 2026-12-12 57.08926 44.09081
#> 1095 Solana (SOL) 2026-12-13 57.47430 44.38818
plot_compare(prices = prices)
```

To see how the coins did against one of them, pass the normalized prices
to
[`relative_prices()`](https://sedzinfo.github.io/golemcrypto/reference/relative_prices.md)
with the `name_symbol` of that coin, the base. Each of the other lines
is then its ratio to the base, 100 at the start: above 100 the coin did
better than the base since then, below it worse, so Ethereum relative to
Bitcoin is the ETH/BTC ratio. Tell
[`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
the base, for the title and a dashed line at 100:

``` r

plot_compare(
  prices = relative_prices(prices = prices, base = "Bitcoin (BTC)"),
  base = "Bitcoin (BTC)"
)
```

## Monthly returns

[`monthly_returns()`](https://sedzinfo.github.io/golemcrypto/reference/monthly_returns.md)
turns a coin’s prices into a matrix of returns in percent, with a row
per year and a column per month.
[`plot_returns_calendar()`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md)
draws it as a heatmap, from red for falls to green for rises:

``` r

returns <- monthly_returns(history = btc)
tail(returns, 3)
#>         Jan    Feb   Mar    Apr   May    Jun  Jul   Aug  Sep   Oct    Nov    Dec
#> 2024   0.75  43.72 16.56 -15.00 11.30  -7.13 3.10 -8.74 7.39 10.87  37.36  -3.13
#> 2025   9.61 -17.61 -2.16  14.12 11.07   2.39 8.05 -6.50 5.38 -3.95 -17.49  -3.19
#> 2026 -10.16 -14.79  1.85  11.83 -3.57 -20.41 7.27 25.05 6.37 -7.32 -23.12 -20.07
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
