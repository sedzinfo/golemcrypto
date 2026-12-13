# Volatility analysis of a coin

Is the coin's recent volatility normal? The analysis looks at the daily
log returns, `log(close(t) / close(t-1))`, in two ways.

**The last month** (`month_days` days, 30 by default): its volatility,
the standard deviation of the daily returns times `sqrt(365)`, against
the year before it and against every past period of the same length; an
F test and the Fligner-Killeen test, which is robust to a few extreme
days, of whether its variance is larger than the year before; its
largest daily move, in standard deviations of the year before; and its
return against every past period of the same length.

**The last days** (`recent_days` days): their return against every past
period of as many days; the same, in standard deviations of the year
before; a GARCH(1,1) model with Student-t errors (see
[`garch_fit()`](https://sedzinfo.github.io/golemcrypto/reference/garch_fit.md)),
fitted to the `garch_years` years before them, which judges each day
against the volatility the model expected for it given the days before;
and each day's volume against the `volume_days` days before it (see
[`volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/volume_ratio.md)),
judged by how often the coin's volume was as far from usual.

**The next days** (`forecast_days` days): the same model, with its
variance brought up to the last day, forecasts the volatility and the
range of the price (see
[`garch_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/garch_forecast.md)),
and gives the value at risk and the expected shortfall of the next day
(see
[`garch_risk()`](https://sedzinfo.github.io/golemcrypto/reference/garch_risk.md)).
A Kupiec test (see
[`kupiec_test()`](https://sedzinfo.github.io/golemcrypto/reference/kupiec_test.md))
checks how often the model's value at risk was exceeded over the last
year. The value at risk and expected shortfall of the last year's daily
returns are given without the model too.

## Usage

``` r
volatility_analysis(
  history,
  month_days = 30,
  recent_days = 2,
  garch_years = 4,
  forecast_days = 7,
  level = 0.95,
  volume_days = 30
)
```

## Arguments

- history:

  Price history of one coin from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  sorted by date. The comparisons use the whole history, so pass all of
  it.

- month_days:

  Days of the volatility window, the "month": 30, or for example 7 for
  the last week or 90 for the last quarter.

- recent_days:

  Days in the recent move, such as 1 for the last day alone.

- garch_years:

  Years of history to fit the GARCH model to.

- forecast_days:

  Days to forecast.

- level:

  Probability of the forecast ranges, and of the value at risk: 0.95 is
  the 95% range and the worst 5% of days.

- volume_days:

  Days before each day whose median volume the day's volume is compared
  with.

## Value

`NULL` when the history is not longer than a year and the longer of
`month_days` and `recent_days`, or the price did not move at all in the
year before the month or the last days, otherwise a list with

- `coin`, `first_date` and `last_date`;

- `month`: a list of the month's measures, see the code;

- `recent`: a list of the measures of the last days, with a `days` data
  frame of each day's return, GARCH measures, `volume`, `volume_ratio`
  and `volume_one_in_days` (`NA` without volume);

- `garch`: the fitted model, or `NULL` when it could not be fitted or
  there are fewer than 500 days before the last days;

- `forecast`: `NULL` without a model, otherwise a list with `days`, a
  data frame with a row per day ahead: its `date`, `sigma` (the daily
  standard deviation the model expects, in percent) and the closes
  `low`, `low_50`, `median`, `high_50` and `high` of the ranges (see
  [`garch_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/garch_forecast.md));
  `sigma` and `sigma_long_run`, the daily standard deviation expected
  for the next day and in the long run; `half_life`, the days for the
  volatility to get half-way back to the long run; `var` and `es`, the
  value at risk and expected shortfall of the next day; and `backtest`,
  the `days`, `exceedances` and `p_value` of the Kupiec test;

- `history_risk`: `var` and `es` of the daily returns of the last
  `days` (365) days, in percent;

- `series`: a data frame with a row per day and the columns `date`,
  `close`, `volume`, `return_pct`, `volume_ratio` (see
  [`volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/volume_ratio.md)),
  `volatility_month` (of the `month_days` days up to the day,
  annualized, in percent), `garch_sigma` (the daily standard deviation
  the model expected, in percent), `garch_z` (the day's move in those
  standard deviations) and `garch_var` (the model's value at risk for
  the day, in percent);

- `settings`: `month_days`, `recent_days`, `garch_years`,
  `forecast_days`, `level` and `volume_days`.

## Examples

``` r
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
analysis <- volatility_analysis(history = btc)
analysis$month$level
#> [1] "elevated"
analysis$recent$days
#>         date return_pct     garch_z one_in_days      volume volume_ratio volume_one_in_days
#> 1 2026-12-10 -7.0279529 -1.31104066   18.685412 30962856740    0.9342722           2.443235
#> 2 2026-12-11  0.1148047  0.01315898    2.034265 25486876649    0.7690401           4.863777
analysis$forecast$days
#>         date    sigma      low   low_50   median  high_50     high
#> 1 2026-12-12 5.508010 42440.97 45826.26 46948.73 48098.70 51935.27
#> 2 2026-12-13 5.510384 40657.47 45247.43 46942.99 48746.45 54164.78
#> 3 2026-12-14 5.512741 39375.09 44825.68 46963.29 49233.03 55976.72
#> 4 2026-12-15 5.515080 38339.74 44473.67 47022.60 49685.76 57620.78
#> 5 2026-12-16 5.517402 37401.22 44196.61 47019.77 50073.29 58962.39
#> 6 2026-12-17 5.519707 36512.59 43916.29 47031.99 50427.44 60331.67
#> 7 2026-12-18 5.521994 35821.86 43686.84 47067.20 50698.58 61521.04
volatility_text(analysis = analysis)
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: elevated"
#> 
#> $month$points
#> [1] "86.7% a year, against 44.2% in the year before and a median of 55.7% for all 30-day periods since 2013: the 83rd percentile."               
#> [2] "Its variance is 3.8 times that of the year before, significant in both tests: the whole month was rougher."                                 
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."
#> [4] "The return of the 30 days, −36.6%, is in the 1st percentile of all 30-day periods: one of the most extreme months."                         
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −6.9% together, a normal fall"
#> 
#> $recent$points
#> [1] "Day by day: 10 Dec −7.03%, 11 Dec +0.11%."                                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about 22 times a year (the 6th percentile)."                                                                                                                          
#> [3] "Against the volatility of the year before, the move is −2.0 standard deviations, which came about 9.5 times a year."                                                                                          
#> [4] "A GARCH model fitted to the 4 years before saw −1.3 and 0.0 standard deviations (−0.9 together), given the volatility it expected: about 1 in 9 days. The days went opposite ways, so they partly cancel out."
#> [5] "The most extreme single day, 10 Dec (−7.03%), was −1.3 standard deviations: a normal fall, about 1 in 19 days (about 20 times a year)."                                                                       
#> [6] "Volume: 10 Dec $31.0bn and 11 Dec $25.5bn, 0.9 and 0.8 times the median of the 30 days before; 11 Dec is normal for the coin, as volume that far below its month came about 75 times a year."                 
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 12 Dec (95% range): −9.6% to +10.7%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 18 Dec (95% range): −23.7% to +31.1%, a close between $35,822 and $61,521."                                              
#> [2] "The model expects the volatility on 12 Dec to be 6% below its long-run level of the last 4 years: it should rise towards it, half-way in 98 days."
#> [3] "Value at risk: on 1 day in 20, the loss on 12 Dec would exceed 7.2%, and average 11.3% on those days (the 95% VaR and expected shortfall)."       
#> [4] "In the last year, the worst 5% of days lost at least 3.8%, and 6.3% on average."                                                                  
#> [5] "Check: losses beyond the model's daily VaR came on 19 of the last 365 days (5.2%), in line with the 5% expected (Kupiec test p = 0.86)."          
#> 
#> 
# the volatility of the last week, and the move of the last day
week <- volatility_analysis(history = btc, month_days = 7, recent_days = 1)
volatility_text(analysis = week)$month$headline
#> [1] "Volatility of the last 7 days: high"
```
