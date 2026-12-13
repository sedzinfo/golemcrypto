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

`analysis`` ``<-`` `[`volatility_analysis`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)`(``history ``=`` ``btc``)`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``analysis``)``$``month`` ``#> $headline`` ``#> [1] "Volatility of the last 30 days: elevated"`` ``#> `` ``#> $points`` ``#> [1] "86.7% a year, against 44.2% in the year before and a median of 55.7% for all 30-day periods since 2013: the 83rd percentile." `` ``#> [2] "Its variance is 3.8 times that of the year before, significant in both tests: the whole month was rougher." `` ``#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."`` ``#> [4] "The return of the 30 days, −36.6%, is in the 1st percentile of all 30-day periods: one of the most extreme months."`

[`volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)
has two more parts, `$recent` for the last 2 days and `$forecast` for
the next 7. The numbers behind the sentences are in the analysis, such
as the forecast ranges of the next closes:

`analysis``$``forecast``$``days`` ``#> date sigma low low_50 median high_50 high`` ``#> 1 2026-12-12 5.508010 42440.97 45826.26 46948.73 48098.70 51935.27`` ``#> 2 2026-12-13 5.510384 40657.47 45247.43 46942.99 48746.45 54164.78`` ``#> 3 2026-12-14 5.512741 39375.09 44825.68 46963.29 49233.03 55976.72`` ``#> 4 2026-12-15 5.515080 38339.74 44473.67 47022.60 49685.76 57620.78`` ``#> 5 2026-12-16 5.517402 37401.22 44196.61 47019.77 50073.29 58962.39`` ``#> 6 2026-12-17 5.519707 36512.59 43916.29 47031.99 50427.44 60331.67`` ``#> 7 2026-12-18 5.521994 35821.86 43686.84 47067.20 50698.58 61521.04`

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

`week`` ``<-`` `[`volatility_analysis`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md)`(``history ``=`` ``btc``, month_days ``=`` ``7``, recent_days ``=`` ``1``)`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``week``)``$``month``$``headline`` ``#> [1] "Volatility of the last 7 days: high"`` `[`volatility_text`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)`(``analysis ``=`` ``week``)``$``recent``$``headline`` ``#> [1] "Last day, 11 Dec: +0.1%, a normal rise"`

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

`falls`` ``<-`` `[`drawdown_analysis`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md)`(``history ``=`` ``btc``)`` `[`drawdown_text`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_text.md)`(``analysis ``=`` ``falls``)``$``now`` ``#> $headline`` ``#> [1] "Now: −62.4% from the all-time high, in its 4th deepest fall"`` ``#> `` ``#> $points`` ``#> [1] "The all-time high: $124,753 on 6 Oct 2025, 431 days ago. The lowest close since: $43,018 on 5 Dec 2026, −65.5%." `` ``#> [2] "Back to the high takes a rise of +165.8% from the last close of $46,930." `` ``#> [3] "Earlier falls as deep as −65.5% or deeper: 3. They got back to their high 847 to 1,127 days (median 1,080) after the peak, and 469 to 721 days (median 716) after the trough. This fall has lasted 431 days so far."`

The falls are in `falls$episodes`, the deepest first. A fall that has
not got back to its high yet is marked `ongoing`:

`columns`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"peak_date"``, ``"trough_date"``, ``"depth_pct"``, ``"recovery_date"``, ``"days_total"``, ``"ongoing"``)`` `[`head`](https://rdrr.io/r/utils/head.html)`(``falls``$``episodes``[``, ``columns``]``)`` ``#> peak_date trough_date depth_pct recovery_date days_total ongoing`` ``#> 1 2013-12-04 2015-01-14 -84.52852 2017-01-04 1127 FALSE`` ``#> 2 2017-12-16 2018-12-15 -83.39901 2020-11-30 1080 FALSE`` ``#> 3 2021-11-08 2022-11-21 -76.63456 2024-03-04 847 FALSE`` ``#> 4 2025-10-06 2026-12-05 -65.51706 <NA> 431 TRUE`` ``#> 5 2021-04-13 2021-07-20 -53.06185 2021-10-19 189 FALSE`` ``#> 6 2013-04-29 2013-07-05 -52.65601 2013-10-15 169 FALSE`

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

`turn`` ``<-`` `[`seasonality_analysis`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md)`(``history ``=`` ``btc``, period ``=`` ``"turn"``)`` `[`seasonality_text`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md)`(``analysis ``=`` ``turn``)``$``groups``$``headline`` ``#> [1] "Turn of the month: mean +0.26% a day; rest of the month: +0.18%"`` `[`seasonality_text`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md)`(``analysis ``=`` ``turn``)``$``chance``$``headline`` ``#> [1] "The differences between the turn of the month and the rest of the month could well be chance (p = 0.18)"`

## Dark mode and saving

Like the price charts, every `plot_` function takes `mode = "dark"` for
a dark page. The charts are plotly objects, and the tables are DT
tables, so
[`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)
saves any of them as a web page:

`htmlwidgets``::`[`saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)`(`[`plot_drawdowns`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)`(``analysis ``=`` ``falls``)``, ``"drawdowns.html"``)`` ``htmlwidgets``::`[`saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)`(`[`drawdown_table`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)`(``analysis ``=`` ``falls``)``, ``"drawdowns_table.html"``)`
