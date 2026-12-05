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
btc <- get_history("Bitcoin (BTC)", as.Date("2013-04-29"))
analysis <- volatility_analysis(btc)
analysis$month$level
#> [1] "elevated"
analysis$recent$days
#>         date return_pct   garch_z one_in_days       volume volume_ratio volume_one_in_days
#> 1 2026-12-03  -10.37424 -4.486579    456.0607 137902486079     4.522770          470.60000
#> 2 2026-12-04  -14.03047 -4.012970    329.5601  95890660337     3.071326           60.33333
analysis$forecast$days
#>         date    sigma      low   low_50   median  high_50     high
#> 1 2026-12-05 5.438211 41033.68 44284.26 45375.13 46492.88 50175.92
#> 2 2026-12-06 5.432451 39437.26 43711.65 45368.67 47125.12 52286.35
#> 3 2026-12-07 5.426735 38167.12 43274.94 45375.85 47612.98 54035.11
#> 4 2026-12-08 5.421061 37223.59 42940.90 45415.57 48042.18 55783.55
#> 5 2026-12-09 5.415430 36321.05 42645.06 45422.60 48409.78 57080.78
#> 6 2026-12-10 5.409842 35512.57 42403.17 45452.35 48736.76 58297.62
#> 7 2026-12-11 5.404296 34828.78 42178.68 45485.50 49058.41 59389.83
volatility_text(analysis)
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: elevated"
#> 
#> $month$points
#> [1] "72.1% a year, against 44.1% in the year before and a median of 55.7% for all 30-day periods since 2013: the 72nd percentile."                                                             
#> [2] "Its variance is 2.7 times that of the year before (F test p = 0.000013), but the robust Fligner test finds no difference (p = 0.068): a few very large days, not a rougher month overall."
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."                                              
#> [4] "The return of the 30 days, −43.6%, is in the 0th percentile of all 30-day periods: one of the most extreme months."                                                                       
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −22.9% together, a rare fall"
#> 
#> $recent$points
#> [1] "Day by day: 3 Dec −10.37%, 4 Dec −14.03%."                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about once every 1.4 years (the 0th percentile)."                                                                                                     
#> [3] "Against the volatility of the year before, the move is −8.0 standard deviations, which came about once every 12.6 years."                                                                     
#> [4] "A GARCH model fitted to the 4 years before saw −4.5 and −4.0 standard deviations (−5.8 together), given the volatility it expected: about 1 in 977 days."                                     
#> [5] "The most extreme single day, 3 Dec (−10.37%), was −4.5 standard deviations: a rare fall, about 1 in 456 days (about once every 1.2 years)."                                                   
#> [6] "Volume: 3 Dec $137.9bn and 4 Dec $95.9bn, 4.5 and 3.1 times the median of the 30 days before; 3 Dec is rare for the coin, as volume that far above its month came about once every 1.3 years."
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 5 Dec (95% range): −9.5% to +10.6%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 11 Dec (95% range): −23.2% to +30.9%, a close between $34,829 and $59,390."                                      
#> [2] "The model expects the volatility on 5 Dec to be 15% above its long-run level of the last 4 years: it should ease, half-way in 81 days."   
#> [3] "Value at risk: on 1 day in 20, the loss on 5 Dec would exceed 7.1%, and average 11.2% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 3.6%, and 6.0% on average."                                                          
#> [5] "Check: losses beyond the model's daily VaR came on 19 of the last 365 days (5.2%), in line with the 5% expected (Kupiec test p = 0.86)."  
#> 
#> 
# the volatility of the last week, and the move of the last day
volatility_text(volatility_analysis(btc, month_days = 7, recent_days = 1))$month$headline
#> [1] "Volatility of the last 7 days: high"
```
