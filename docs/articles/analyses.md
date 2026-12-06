# Volatility, drawdowns and seasonality

The Volatility, Drawdowns and Seasonality tabs of the [golemcrypto
app](https://sedzinfo-golemcrypto.share.connect.posit.cloud/) work the
same way in R. An `_analysis()` function does the calculations, and its
result goes to three functions:

- `_text()` sums it up in sentences, as the app does above its charts;
- `plot_` draws its chart;
- `_table()`, for drawdowns and seasonality, shows its numbers as a
  sortable table.

All three analyses compare the present with a coin’s past, so pass them
the whole history. [Price charts in
R](https://sedzinfo.github.io/golemcrypto/articles/golemcrypto.md) shows
how to find coins and download their prices.

[`library`](https://rdrr.io/r/base/library.html)`(`[`golemcrypto`](https://sedzinfo.github.io/golemcrypto/)`)`` ``btc`` ``<-`` `[`get_history`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)`(``labels ``=`` ``"Bitcoin (BTC)"``, start_date ``=`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(``"2013-04-29"``)``)`

## Volatility

[`volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)
asks whether the volatility of the last 30 days, and the move of the
last 2 days, are normal for the coin. It compares them with the coin’s
history and with a GARCH(1,1) model, and forecasts the next 7 days. It
needs more than a year of history.

`analysis`` ``<-`` `[`volatility_analysis`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)`(``history ``=`` ``btc``)`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``analysis``)``$``month`` ``#> $headline`` ``#> [1] "Volatility of the last 30 days: elevated"`` ``#> `` ``#> $points`` ``#> [1] "71.8% a year, against 44.4% in the year before and a median of 55.7% for all 30-day periods since 2013: the 72nd percentile." `` ``#> [2] "Its variance is 2.6 times that of the year before (F test p = 0.00002), but the robust Fligner test finds no difference (p = 0.081): a few very large days, not a rougher month overall."`` ``#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years." `` ``#> [4] "The return of the 30 days, −43.4%, is in the 1st percentile of all 30-day periods: one of the most extreme months."`

[`volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)
has two more parts, `$recent` for the last 2 days and `$forecast` for
the next 7. The numbers behind the sentences are in the analysis, such
as the forecast ranges of the next closes:

`analysis``$``forecast``$``days`` ``#> date sigma low low_50 median high_50 high`` ``#> 1 2026-12-06 5.454938 38941.11 42015.18 43033.36 44076.22 47555.66`` ``#> 2 2026-12-07 5.458174 37361.90 41467.16 43044.40 44676.40 49640.09`` ``#> 3 2026-12-08 5.461391 36173.38 41070.53 43044.10 45121.91 51278.17`` ``#> 4 2026-12-09 5.464591 35238.34 40765.19 43086.51 45536.20 52709.11`` ``#> 5 2026-12-10 5.467773 34332.63 40502.50 43076.03 45895.59 54117.90`` ``#> 6 2026-12-11 5.470937 33661.79 40248.79 43085.87 46201.03 55296.58`` ``#> 7 2026-12-12 5.474083 32995.61 40035.58 43101.37 46472.74 56492.44`

[`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
draws three panels:

- the volatility of every 30-day period of the history, with its median
  and 95th percentile;
- each of the last 90 days, as its move in the standard deviations the
  GARCH model expected;
- the last 30 closes, followed by the forecast.

[`plot_volatility`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)`(``analysis ``=`` ``analysis``)`

[`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
draws the lower panel on its own: the last 30 closes, then the median
close of the next 7 days, with the ranges of the middle half and of 95%
around it. Hover over the median line for the ranges of a day:

[`plot_forecast`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)`(``analysis ``=`` ``analysis``)`

The arguments of
[`volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)
change the periods. For example, `month_days = 7` and `recent_days = 1`
ask about the last week and the last day:

`week`` ``<-`` `[`volatility_analysis`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)`(``history ``=`` ``btc``, month_days ``=`` ``7``, recent_days ``=`` ``1``)`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``week``)``$``month``$``headline`` ``#> [1] "Volatility of the last 7 days: high"`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``week``)``$``recent``$``headline`` ``#> [1] "Last day, 5 Dec: −5.2%, a normal fall"`

[`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
takes `days` for the days of the middle panel and `context_days` for the
closes before the forecast, which
[`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
takes too. The length and the probability of the forecast are set in
[`volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md),
with `forecast_days` and `level`. For example, the next 14 days with 90%
ranges, after the last 60 closes:

`two_weeks`` ``<-`` `[`volatility_analysis`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)`(``history ``=`` ``btc``, forecast_days ``=`` ``14``, level ``=`` ``0.9``)`` `[`plot_forecast`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)`(``analysis ``=`` ``two_weeks``, context_days ``=`` ``60``)`

## Drawdowns

[`drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md)
measures how far the coin is below its all-time high, and lists its
earlier falls of 20% or more with how long they took to recover:

`falls`` ``<-`` `[`drawdown_analysis`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md)`(``history ``=`` ``btc``)`` `[`drawdown_text`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_text.md)`(``analysis ``=`` ``falls``)``$``now`` ``#> $headline`` ``#> [1] "Now: −65.5% from the all-time high, in its 4th deepest fall"`` ``#> `` ``#> $points`` ``#> [1] "The all-time high: $124,753 on 6 Oct 2025, 425 days ago. The lowest close since: $43,018 on 5 Dec 2026, −65.5%." `` ``#> [2] "Back to the high takes a rise of +190.0% from the last close of $43,018." `` ``#> [3] "Earlier falls as deep as −65.5% or deeper: 3. They got back to their high 847 to 1,127 days (median 1,080) after the peak, and 469 to 721 days (median 716) after the trough. This fall has lasted 425 days so far."`

The falls are in `falls$episodes`, the deepest first. A fall that has
not got back to its high yet is marked `ongoing`:

`columns`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"peak_date"``, ``"trough_date"``, ``"depth_pct"``, ``"recovery_date"``, ``"days_total"``, ``"ongoing"``)`` `[`head`](https://rdrr.io/r/utils/head.html)`(``falls``$``episodes``[``, ``columns``]``)`` ``#> peak_date trough_date depth_pct recovery_date days_total ongoing`` ``#> 1 2013-12-04 2015-01-14 -84.52852 2017-01-04 1127 FALSE`` ``#> 2 2017-12-16 2018-12-15 -83.39901 2020-11-30 1080 FALSE`` ``#> 3 2021-11-08 2022-11-21 -76.63456 2024-03-04 847 FALSE`` ``#> 4 2025-10-06 2026-12-05 -65.51706 <NA> 425 TRUE`` ``#> 5 2021-04-13 2021-07-20 -53.06185 2021-10-19 189 FALSE`` ``#> 6 2013-04-29 2013-07-05 -52.65601 2013-10-15 169 FALSE`

[`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)
draws the close on a log scale with the all-time high so far, and under
it the drawdown. The falls are shaded from their peak to their recovery,
and their troughs are numbered by depth:

[`plot_drawdowns`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)`(``analysis ``=`` ``falls``)`

[`drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)
shows the same falls as a sortable table:

[`drawdown_table`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)`(``analysis ``=`` ``falls``)`

To list smaller falls as well, lower `min_depth`, for example
`drawdown_analysis(history = btc, min_depth = 10)`.

## Seasonality

[`seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md)
asks whether some periods bring better returns than others. The period
is one of:

- `"day"`, the days of the week;
- `"week"`, the weeks of the year;
- `"month"`, the months;
- `"year"`, the years of the four-year halving cycle of Bitcoin.

or a calendar effect of the stock market, its returns against the rest:

- `"turn"`, the turn of the month: the last day of a month and the first
  3 of the next;
- `"santa"`, the Santa rally: the last 5 days of December and the first
  2 of January;
- `"half"`, Sell in May: May to October against November to April.

A Kruskal-Wallis test then asks whether the differences could be chance.

`months`` ``<-`` `[`seasonality_analysis`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md)`(``history ``=`` ``btc``, period ``=`` ``"month"``)`` ``text`` ``<-`` `[`seasonality_text`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md)`(``analysis ``=`` ``months``)`` ``text``$``groups``$``headline`` ``#> [1] "Best month: November, mean +37.2%; worst: September, −2.5%"`` ``text``$``chance``$``headline`` ``#> [1] "The differences between the months could well be chance (p = 0.38)"`

The `$points` of each part give the details, such as the p-value of the
test and how many months it compared.

[`plot_seasonality()`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md)
shows the mean return of each group, with the median as a diamond, and
under it the share of returns above 0. Hover over a bar for all the
numbers of its group:

[`plot_seasonality`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md)`(``analysis ``=`` ``months``)`

[`seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_table.md)
shows the numbers as a table:

[`seasonality_table`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_table.md)`(``analysis ``=`` ``months``)`

The other periods work the same way, for example the days of the week:

[`plot_seasonality`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md)`(``analysis ``=`` `[`seasonality_analysis`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md)`(``history ``=`` ``btc``, period ``=`` ``"day"``)``)`

and the calendar effects, for example the turn of the month, whose two
groups are the days of the turn and the rest of the month:

`turn`` ``<-`` `[`seasonality_analysis`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md)`(``history ``=`` ``btc``, period ``=`` ``"turn"``)`` `[`seasonality_text`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md)`(``analysis ``=`` ``turn``)``$``groups``$``headline`` ``#> [1] "Turn of the month: mean +0.26% a day; rest of the month: +0.17%"`` `[`seasonality_text`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md)`(``analysis ``=`` ``turn``)``$``chance``$``headline`` ``#> [1] "The differences between the turn of the month and the rest of the month could well be chance (p = 0.17)"`

## Dark mode and saving

Like the price charts, every `plot_` function takes `mode = "dark"` for
a dark page. The charts are plotly objects, and the tables are DT
tables, so
[`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)
saves any of them as a web page:

`htmlwidgets``::`[`saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)`(`[`plot_drawdowns`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)`(``analysis ``=`` ``falls``)``, ``"drawdowns.html"``)`` ``htmlwidgets``::`[`saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)`(`[`drawdown_table`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)`(``analysis ``=`` ``falls``)``, ``"drawdowns_table.html"``)`
