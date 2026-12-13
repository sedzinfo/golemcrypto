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

[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"golemcrypto"``,`` `` repos ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"https://sedzinfo.r-universe.dev"``, ``"https://cloud.r-project.org"``)`` ``)`

[`library`](https://rdrr.io/r/base/library.html)`(`[`golemcrypto`](https://sedzinfo.github.io/golemcrypto/)`)`

The prices need no API key. They come from CoinMarketCap through the
crypto2 package.

## Find a coin

Coins are picked by their label, such as `"Bitcoin (BTC)"`.
[`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)
lists all active coins, and its `name_symbol` column holds the labels:

`coins`` ``<-`` `[`get_coins`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)`(``)`` `[`head`](https://rdrr.io/r/utils/head.html)`(``coins``$``name_symbol``)`` ``#> [1] "Bitcoin (BTC)" "Litecoin (LTC)" "Namecoin (NMC)" "Terracoin (TRC)" "Peercoin (PPC)" "Novacoin (NVC)"`` `[`grep`](https://rdrr.io/r/base/grep.html)`(``"^Ethereum"``, ``coins``$``name_symbol``, value ``=`` ``TRUE``)`` ``#> [1] "Ethereum (ETH)" "Ethereum Classic (ETC)" "Ethereum Name Service (ENS)" "EthereumPoW (ETHW)" "EthereumFair (ETHF)"`

## Download the prices

[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)
downloads the daily prices of one or more coins from a start date on, a
year ago by default. CoinMarketCap’s data starts on 29 April 2013:

`btc`` ``<-`` `[`get_history`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)`(``labels ``=`` ``"Bitcoin (BTC)"``, start_date ``=`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(``"2013-04-29"``)``)`` `[`tail`](https://rdrr.io/r/utils/head.html)`(``btc``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"timestamp"``, ``"open"``, ``"high"``, ``"low"``, ``"close"``, ``"volume"``)``]``)`` ``#> timestamp open high low close volume`` ``#> 4970 2026-12-06 43018.33 47245.13 42900.93 46408.95 40450212875`` ``#> 4971 2026-12-07 46408.95 48720.71 45854.12 47403.43 45959781146`` ``#> 4972 2026-12-08 47403.43 48131.64 46182.97 47297.52 27815064233`` ``#> 4973 2026-12-09 47297.52 51023.45 46805.16 50420.13 38810752320`` ``#> 4974 2026-12-10 50420.13 50432.03 46658.89 46876.63 30962856740`` ``#> 4975 2026-12-11 46876.63 47395.78 45646.02 46930.44 25486876649`

Each coin’s prices are kept on disk between R sessions. Later calls
download only the days since the last one, so they are fast.

## Candlestick chart

[`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
draws the daily open, high, low and close prices of one coin as candles,
with a line through the close and its 50- and 200-day moving averages.
The smaller charts underneath show the trading volume and the drawdown:
how far the price is below its all-time high so far.

[`plot_timeseries`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)`(``history ``=`` ``btc``)`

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

[`plot_timeseries`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)`(``history ``=`` ``btc``, averages ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``20``, ``100``)``, show_drawdown ``=`` ``FALSE``)`

`bollinger = TRUE` adds the Bollinger bands around the prices: the
20-day average and two standard deviations of the last 20 closes above
and below it. `show_rsi = TRUE` adds a panel under the prices with the
14-day relative strength index, from 0 to 100, with dashed lines at 30
and 70:

[`plot_timeseries`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)`(``history ``=`` ``btc``, bollinger ``=`` ``TRUE``, show_rsi ``=`` ``TRUE``)`

[`bollinger_bands()`](https://sedzinfo.github.io/golemcrypto/reference/bollinger_bands.md)
and [`rsi()`](https://sedzinfo.github.io/golemcrypto/reference/rsi.md)
calculate them, for your own charts or tables:

`indicators`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` date ``=`` ``btc``$``timestamp``, close ``=`` ``btc``$``close``,`` `` `[`bollinger_bands`](https://sedzinfo.github.io/golemcrypto/reference/bollinger_bands.md)`(``close ``=`` ``btc``$``close``)``, rsi ``=`` `[`rsi`](https://sedzinfo.github.io/golemcrypto/reference/rsi.md)`(``close ``=`` ``btc``$``close``)`` ``)`` `[`tail`](https://rdrr.io/r/utils/head.html)`(``indicators``, ``3``)`` ``#> date close middle upper lower rsi`` ``#> 4973 2026-12-09 50420.13 55586.33 67987.21 43185.46 34.68179`` ``#> 4974 2026-12-10 46876.63 54990.22 67853.65 42126.78 30.17364`` ``#> 4975 2026-12-11 46930.44 54332.03 67428.49 41235.58 30.32178`

## Compare coins

To compare several coins, download them together and pass them through
[`normalize_prices()`](https://sedzinfo.github.io/golemcrypto/reference/normalize_prices.md).
It starts every coin at 100 on the first date on which all of them have
data, so 150 means the price rose by half since that date:

`history`` ``<-`` `[`get_history`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)`(``labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Bitcoin (BTC)"``, ``"Ethereum (ETH)"``, ``"Solana (SOL)"``)``)`` ``prices`` ``<-`` `[`normalize_prices`](https://sedzinfo.github.io/golemcrypto/reference/normalize_prices.md)`(``history ``=`` ``history``)`` `[`tail`](https://rdrr.io/r/utils/head.html)`(``prices``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"name_symbol"``, ``"timestamp"``, ``"close"``, ``"index"``)``]``)`` ``#> name_symbol timestamp close index`` ``#> 1090 Solana (SOL) 2026-12-06 61.24932 46.28728`` ``#> 1091 Solana (SOL) 2026-12-07 59.24806 44.77489`` ``#> 1092 Solana (SOL) 2026-12-08 59.65034 45.07890`` ``#> 1093 Solana (SOL) 2026-12-09 62.38412 47.14487`` ``#> 1094 Solana (SOL) 2026-12-10 57.87916 43.74039`` ``#> 1095 Solana (SOL) 2026-12-11 57.27343 43.28263`` `[`plot_compare`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)`(``prices ``=`` ``prices``)`

To see how the coins did against one of them, pass the normalized prices
to
[`relative_prices()`](https://sedzinfo.github.io/golemcrypto/reference/relative_prices.md)
with the `name_symbol` of that coin, the base. Each of the other lines
is then its ratio to the base, 100 at the start: above 100 the coin did
better than the base since then, below it worse, so Ethereum relative to
Bitcoin is the ETH/BTC ratio. Tell
[`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
the base, for the title and a dashed line at 100:

[`plot_compare`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)`(`` `` prices ``=`` `[`relative_prices`](https://sedzinfo.github.io/golemcrypto/reference/relative_prices.md)`(``prices ``=`` ``prices``, base ``=`` ``"Bitcoin (BTC)"``)``,`` `` base ``=`` ``"Bitcoin (BTC)"`` ``)`

## Monthly returns

[`monthly_returns()`](https://sedzinfo.github.io/golemcrypto/reference/monthly_returns.md)
turns a coin’s prices into a matrix of returns in percent, with a row
per year and a column per month.
[`plot_returns_calendar()`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md)
draws it as a heatmap, from red for falls to green for rises:

`returns`` ``<-`` `[`monthly_returns`](https://sedzinfo.github.io/golemcrypto/reference/monthly_returns.md)`(``history ``=`` ``btc``)`` `[`tail`](https://rdrr.io/r/utils/head.html)`(``returns``, ``3``)`` ``#> Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec`` ``#> 2024 0.75 43.72 16.56 -15.00 11.30 -7.13 3.10 -8.74 7.39 10.87 37.36 -3.13`` ``#> 2025 9.61 -17.61 -2.16 14.12 11.07 2.39 8.05 -6.50 5.38 -3.95 -17.49 -3.19`` ``#> 2026 -10.16 -14.79 1.85 11.83 -3.57 -20.41 7.27 25.05 6.37 -7.32 -23.12 -21.17`` `[`plot_returns_calendar`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md)`(``calendar ``=`` ``returns``, label ``=`` ``"Bitcoin (BTC)"``)`

## Dark mode

Every chart function has a `mode` argument. `mode = "dark"` uses light
text and grid lines on a transparent background, for a page with a dark
background. On this page, which is light, its text would not show, so
the code is not run here:

[`plot_timeseries`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)`(``history ``=`` ``btc``, mode ``=`` ``"dark"``)`

## Save or change a chart

The charts are plotly objects, so the functions of the plotly and
htmlwidgets packages work on them. To save a chart as a web page that
opens in any browser:

`chart`` ``<-`` `[`plot_compare`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)`(``prices ``=`` ``prices``)`` ``htmlwidgets``::`[`saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)`(``chart``, ``"compare.html"``)`

To change the layout, for example to add a title:

`plotly``::``layout``(``chart``, title ``=`` ``"Bitcoin, Ethereum and Solana over the last year"``)`
