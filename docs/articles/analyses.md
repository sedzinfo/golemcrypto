# Volatility, drawdowns and seasonality

The Volatility, Drawdowns and Seasonality tabs of the [golemcrypto
app](https://sedzinfo-golemcrypto.share.connect.posit.cloud/) work the
same way in R. A `compute_*_analysis()` function does the calculations,
and its result goes to three functions:

- `generate_*_text()` sums it up in sentences, as the app does below its
  charts;
- `plot_*()` draws its chart;
- `generate_*_table()`, for drawdowns and seasonality, shows its numbers
  as a sortable table.

All three analyses compare the present with a coin’s past, so pass them
the whole history. [Price charts in
R](https://sedzinfo.github.io/golemcrypto/articles/golemcrypto.md) shows
how to find coins and download their prices.

``` r
library(golemcrypto)
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
```

## Volatility

[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)
asks whether the volatility of the last 30 days, and the move of the
last 2 days, are normal for the coin. It compares them with the coin’s
history and with a GARCH(1,1) model, and forecasts the next 7 days. It
needs more than a year of history.

With the close c_t of day t, it works on the log returns r_t = \ln(c_t /
c\_{t-1}). The volatility of a period of m days, annualized with 365
days, is

\sigma\_{month} = s_m \sqrt{365}

where s_m is the standard deviation of its m daily returns, and it is
compared with the year before by the ratio of variances F = s_m^2 /
s\_{year}^2. The GARCH(1,1) model gives each day a variance that follows
the day before:

\sigma_t^2 = \omega + \alpha e\_{t-1}^2 + \beta \sigma\_{t-1}^2

where e_t is the return of day t minus its mean, and the model is fitted
with Student-t errors. The forecast of the next days, and the value at
risk, come from the same variance. The help page of
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)
has the details.

``` r
analysis <- compute_volatility_analysis(history = btc)
text <- generate_volatility_text(analysis = analysis)
text$month$headline
#> [1] "Volatility of the last 30 days: high"
writeLines(strwrap(paste("-", text$month$points), width = 70, exdent = 2))
#> - 90.5% a year, against 44.5% in the year before and a median of
#>   55.8% for all 30-day periods since 2013: the 85th percentile.
#> - Its variance is 4.1 times that of the year before, significant in
#>   both tests: the whole month was rougher.
#> - The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of
#>   the year before: rare, as days that large come about once every 4.2
#>   years.
#> - The return of the 30 days, −17.5%, is in the 13th percentile of all
#>   30-day periods: a weak month.
```

[`generate_volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/generate_volatility_text.md)
has two more parts, `$recent` for the last 2 days and `$forecast` for
the next 7. Each has a `headline` and `points`, a character vector of
sentences. The numbers behind the sentences are in the analysis, such as
the forecast ranges of the next closes:

``` r
analysis$forecast$days
#>         date    sigma      low   low_50   median  high_50     high
#> 1 2026-12-29 3.705979 45781.96 48200.62 48985.17 49782.48 52412.49
#> 2 2026-12-30 3.726318 44524.49 47784.95 48997.58 50244.57 53967.97
#> 3 2026-12-31 3.746423 43541.51 47470.60 49010.41 50596.43 55128.51
#> 4 2027-01-01 3.766299 42790.38 47234.94 49036.11 50921.97 56232.43
#> 5 2027-01-02 3.785950 42008.43 47031.35 49074.29 51187.56 57181.20
#> 6 2027-01-03 3.805380 41444.31 46827.81 49085.44 51441.06 58050.64
#> 7 2027-01-04 3.824593 40855.36 46660.59 49091.48 51667.62 58972.52
```

[`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
draws three panels:

- the volatility of every 30-day period of the history, with its median
  and 95th percentile;
- each of the last 90 days, as its move in the standard deviations the
  GARCH model expected;
- the last 30 closes, followed by the forecast.

``` r
plot_volatility(analysis = analysis)
```

[`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
draws the lower panel on its own: the last 30 closes, then the median
close of the next 7 days, with the ranges of the middle half and of 95%
around it. Hover over the median line for the ranges of a day:

``` r
plot_forecast(analysis = analysis)
```

The arguments of
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)
change the periods. For example, `month_days = 7` and `recent_days = 1`
ask about the last week and the last day:

``` r
week <- compute_volatility_analysis(history = btc, month_days = 7, recent_days = 1)
generate_volatility_text(analysis = week)$month$headline
#> [1] "Volatility of the last 7 days: elevated"
generate_volatility_text(analysis = week)$recent$headline
#> [1] "Last day, 28 Dec: −0.6%, a normal fall"
```

[`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
takes `days` for the days of the middle panel and `context_days` for the
closes before the forecast, which
[`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
takes too. The length and the probability of the forecast are set in
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md),
with `forecast_days` and `level`. For example, the next 14 days with 90%
ranges, after the last 60 closes:

``` r
two_weeks <- compute_volatility_analysis(history = btc, forecast_days = 14, level = 0.9)
plot_forecast(analysis = two_weeks, context_days = 60)
```

## Drawdowns

[`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)
measures how far the coin is below its all-time high, and lists its
earlier falls of 20% or more with how long they took to recover:

``` r
falls <- compute_drawdown_analysis(history = btc)
now <- generate_drawdown_text(analysis = falls)$now
now$headline
#> [1] "Now: −60.8% from the all-time high, in its 4th deepest fall"
writeLines(strwrap(paste("-", now$points), width = 70, exdent = 2))
#> - The all-time high: $124,753 on 6 Oct 2025, 448 days ago. The lowest
#>   close since: $43,018 on 5 Dec 2026, −65.5%.
#> - Back to the high takes a rise of +154.8% from the last close of
#>   $48,965.
#> - Earlier falls as deep as −65.5% or deeper: 3. They got back to
#>   their high 847 to 1,127 days (median 1,080) after the peak, and 469
#>   to 721 days (median 716) after the trough. This fall has lasted 448
#>   days so far.
```

The falls are in `falls$episodes`, the deepest first. A fall that has
not gotten back to its high yet is marked `ongoing`. With the close P_t
of day t and the highest close up to that day H_t, the drawdown is

D_t = \left( \frac{P_t}{H_t} - 1 \right) \times 100

and the depth of a fall is the same ratio at its trough:

``` r
columns <- c("peak_date", "trough_date", "depth_pct", "recovery_date", "days_total", "ongoing")
head(falls$episodes[, columns])
#>    peak_date trough_date depth_pct recovery_date days_total ongoing
#> 1 2013-12-04  2015-01-14 -84.52852    2017-01-04       1127   FALSE
#> 2 2017-12-16  2018-12-15 -83.39901    2020-11-30       1080   FALSE
#> 3 2021-11-08  2022-11-21 -76.63456    2024-03-04        847   FALSE
#> 4 2025-10-06  2026-12-05 -65.51706          <NA>        448    TRUE
#> 5 2021-04-13  2021-07-20 -53.06185    2021-10-19        189   FALSE
#> 6 2013-04-29  2013-07-05 -52.65601    2013-10-15        169   FALSE
```

[`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)
draws the close on a log scale with the all-time high so far, and under
it the drawdown. The falls are shaded from their peak to their recovery,
and their troughs are numbered by depth:

``` r
plot_drawdowns(analysis = falls)
```

[`generate_drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/generate_drawdown_table.md)
shows the same falls as a sortable table:

``` r
generate_drawdown_table(analysis = falls)
```

To list smaller falls as well, lower `min_depth`, for example
`compute_drawdown_analysis(history = btc, min_depth = 10)`.

## Seasonality

[`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)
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

The return of a period is r_k = (C_k / C\_{k-1} - 1) \times 100, with
C_k the last close of period k. A Kruskal-Wallis test then asks whether
the differences could be chance. With k groups, N returns in all, and
R_g the sum of the ranks of the n_g returns of group g, its statistic,
before the correction for ties, is

H = \frac{12}{N (N + 1)} \sum\_{g=1}^{k} \frac{R_g^2}{n_g} - 3 (N + 1)

and its p-value comes from a chi-squared distribution with k - 1 degrees
of freedom.

``` r
months <- compute_seasonality_analysis(history = btc, period = "month")
text <- generate_seasonality_text(analysis = months)
text$groups$headline
#> [1] "Best month: November, mean +37.2%; worst: September, −2.5%"
text$chance$headline
#> [1] "The differences between the months could well be chance (p = 0.38)"
```

The `$points` of each part give the details, such as the p-value of the
test and how many months it compared.

[`plot_seasonality()`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md)
shows the mean return of each group, with the median as a diamond, and
under it the share of returns above 0. Hover over a bar for all the
numbers of its group:

``` r
plot_seasonality(analysis = months)
```

[`generate_seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/generate_seasonality_table.md)
shows the numbers as a table:

``` r
generate_seasonality_table(analysis = months)
```

The other periods work the same way, for example the days of the week:

``` r
plot_seasonality(analysis = compute_seasonality_analysis(history = btc, period = "day"))
```

and the calendar effects, for example the turn of the month, whose two
groups are the days of the turn and the rest of the month:

``` r
turn <- compute_seasonality_analysis(history = btc, period = "turn")
generate_seasonality_text(analysis = turn)$groups$headline
#> [1] "Turn of the month: mean +0.26% a day; rest of the month: +0.18%"
generate_seasonality_text(analysis = turn)$chance$headline
#> [1] "The differences between the turn of the month and the rest of the month could well be chance (p = 0.18)"
```

## Dark mode and saving

Like the price charts, every `plot_` function takes `mode = "dark"` for
a dark page. The charts are plotly objects, and the tables are DT
tables, so
[`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)
saves any of them as a web page:

``` r
htmlwidgets::saveWidget(plot_drawdowns(analysis = falls), "drawdowns.html")
htmlwidgets::saveWidget(generate_drawdown_table(analysis = falls), "drawdowns_table.html")
```
