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
#>         date  return_pct     garch_z one_in_days      volume volume_ratio volume_one_in_days
#> 1 2026-12-12  1.43109053  0.25263649    2.883988 16254288523    0.4904563           28.92638
#> 2 2026-12-13 -0.03421607 -0.01382274    2.035537 15309304138    0.4619424           41.72566
analysis$forecast$days
#>         date    sigma      low   low_50   median  high_50     high
#> 1 2026-12-14 5.004057 43407.43 46555.78 47603.96 48675.74 52206.20
#> 2 2026-12-15 5.003724 41829.75 46009.60 47621.86 49259.41 54245.13
#> 3 2026-12-16 5.003394 40590.24 45612.36 47640.24 49745.30 55780.63
#> 4 2026-12-17 5.003067 39617.73 45304.01 47657.22 50151.87 57313.60
#> 5 2026-12-18 5.002744 38769.73 44996.06 47677.36 50513.06 58548.49
#> 6 2026-12-19 5.002424 38077.35 44758.34 47678.49 50814.14 59695.87
#> 7 2026-12-20 5.002107 37366.91 44560.06 47720.09 51089.92 60793.64
volatility_text(analysis = analysis)
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: elevated"
#> 
#> $month$points
#> [1] "86.3% a year, against 44.5% in the year before and a median of 55.7% for all 30-day periods since 2013: the 83rd percentile."               
#> [2] "Its variance is 3.8 times that of the year before, significant in both tests: the whole month was rougher."                                 
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."
#> [4] "The return of the 30 days, −30.3%, is in the 3rd percentile of all 30-day periods: one of the most extreme months."                         
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: +1.4% together, a normal rise"
#> 
#> $recent$points
#> [1] "Day by day: 12 Dec +1.43%, 13 Dec −0.03%."                                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about 127 times a year (the 65th percentile)."                                                                                                                        
#> [3] "Against the volatility of the year before, the move is +0.4 standard deviations, which came about 107 times a year."                                                                                          
#> [4] "A GARCH model fitted to the 4 years before saw +0.3 and 0.0 standard deviations (+0.2 together), given the volatility it expected: about 1 in 3 days. The days went opposite ways, so they partly cancel out."
#> [5] "The most extreme single day, 12 Dec (+1.43%), was +0.3 standard deviations: a normal rise, about 1 in 3 days (about 127 times a year)."                                                                       
#> [6] "Volume: 12 Dec $16.3bn and 13 Dec $15.3bn, 0.5 and 0.5 times the median of the 30 days before; 13 Dec is unusual for the coin, as volume that far below its month came about 8.7 times a year."               
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 14 Dec (95% range): −8.8% to +9.7%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 20 Dec (95% range): −21.5% to +27.8%, a close between $37,367 and $60,794."                                       
#> [2] "The model expects the volatility on 14 Dec to be close to its long-run level of the last 4 years."                                         
#> [3] "Value at risk: on 1 day in 20, the loss on 14 Dec would exceed 6.6%, and average 10.4% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 3.8%, and 6.3% on average."                                                           
#> [5] "Check: losses beyond the model's daily VaR came on 20 of the last 365 days (5.5%), in line with the 5% expected (Kupiec test p = 0.68)."   
#> 
#> 
# the volatility of the last week, and the move of the last day
week <- volatility_analysis(history = btc, month_days = 7, recent_days = 1)
volatility_text(analysis = week)$month$headline
#> [1] "Volatility of the last 7 days: elevated"
```
