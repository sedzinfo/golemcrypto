# Analyze the volatility of a coin

Analyzes whether the recent volatility of a coin is normal, from the
daily log returns of its price history, in three parts: the last month,
the last days and the next days.

## Usage

``` r
compute_volatility_analysis(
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

  price history of one coin from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  sorted by date; the comparisons use the whole history, so pass all of
  it

- month_days:

  days of the volatility window, the "month": 30, or for example 7 for
  the last week or 90 for the last quarter

- recent_days:

  days in the recent move, such as 1 for the last day alone

- garch_years:

  years of history to fit the GARCH model to

- forecast_days:

  days to forecast

- level:

  probability of the forecast ranges, and of the value at risk: 0.95 is
  the 95% range and the worst 5% of days

- volume_days:

  days before each day whose median volume the day's volume is compared
  with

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
  [`compute_garch_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_forecast.md));
  `sigma` and `sigma_long_run`, the daily standard deviation expected
  for the next day and in the long run; `half_life`, the days for the
  volatility to get halfway back to the long run; `var` and `es`, the
  value at risk and expected shortfall of the next day; and `backtest`,
  the `days`, `exceedances` and `p_value` of the Kupiec test;

- `history_risk`: `var` and `es` of the daily returns of the last
  `days` (365) days, in percent;

- `series`: a data frame with a row per day and the columns `date`,
  `close`, `volume`, `return_pct`, `volume_ratio` (see
  [`compute_volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volume_ratio.md)),
  `volatility_month` (of the `month_days` days up to the day,
  annualized, in percent), `garch_sigma` (the daily standard deviation
  the model expected, in percent), `garch_z` (the day's move in those
  standard deviations) and `garch_var` (the model's value at risk for
  the day, in percent);

- `settings`: `month_days`, `recent_days`, `garch_years`,
  `forecast_days`, `level` and `volume_days`

## Details

The analysis starts from the daily log returns \$\$r_t =
\ln\frac{c_t}{c\_{t-1}}\$\$ where \\c_t\\ is the close of day \\t\\, and
shows them as percent changes, \\100 (e^{x} - 1)\\.

**The last month** (`month_days` days, 30 by default): its volatility,
the sample standard deviation \\s_m\\ of its \\m\\ daily returns
annualized with 365 days, \$\$\sigma\_{month} = s_m \sqrt{365}\$\$
against the year before it and against every past period of the same
length; an F test of whether its variance is larger than that of the
year before, \$\$F = \frac{s_m^2}{s\_{year}^2}\$\$ and the
Fligner-Killeen test, which is robust to a few extreme days, of whether
it differs; its largest daily move in standard deviations of the year
before, \\\max \|r_t\| / s\_{year}\\; and its return against every past
period of the same length.

**The last days** (`recent_days` days): their return against every past
period of as many days; the same, in standard deviations of the year
before, for \\k\\ days \$\$z = \frac{\sum\_{i=1}^{k}
r\_{n-k+i}}{s\_{year} \sqrt{k}}\$\$ where \\s\_{year}\\ is the standard
deviation of the 365 days before the \\k\\ days; a GARCH(1,1) model with
Student-t errors (see
[`compute_garch_fit()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_fit.md)),
fitted to the `garch_years` years before them, which judges each day
against the volatility the model expected for it given the days before,
\$\$z_t = \frac{e_t}{\sigma_t}\$\$ with \\e_t\\ the return of the day in
percent minus the mean of the model and \\\sigma_t\\ from
[`compute_garch_variance()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_variance.md),
and for the days together \$\$z = \frac{\sum_t e_t}{\sqrt{\sum_t
\sigma_t^2}}\$\$ where each is turned into how often a move that large
comes with
[`compute_tail_probability()`](https://sedzinfo.github.io/golemcrypto/reference/compute_tail_probability.md);
and each day's volume against the `volume_days` days before it (see
[`compute_volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volume_ratio.md)),
judged by how often the coin's volume was as far from usual.

**The next days** (`forecast_days` days): the same model, with its
variance brought up to the last day, forecasts the volatility and the
range of the price (see
[`compute_garch_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_forecast.md)),
and gives the value at risk and the expected shortfall of the next day
(see
[`compute_garch_risk()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_risk.md)).
A Kupiec test (see
[`compute_kupiec_test()`](https://sedzinfo.github.io/golemcrypto/reference/compute_kupiec_test.md))
checks how often the model's value at risk was exceeded over the last
year. The value at risk and expected shortfall of the last year's daily
returns are given without the model too: with \\R\\ the percent changes
of the last 365 days, \\q\\ their quantile of probability \\1 - \ell\\,
and \\\ell\\ the `level`, \$\$\mathrm{VaR} = -q \qquad \mathrm{ES} =
-\mathrm{mean}(R \mid R \le q)\$\$ The model's value at risk for each
day of the series is \\100 (1 - e^{(\mu + \sigma_t q\_{1-\ell}) /
100})\\, with \\q\_{1-\ell}\\ from
[`compute_t_quantile()`](https://sedzinfo.github.io/golemcrypto/reference/compute_t_quantile.md).

## Examples

``` r
# a coin of 1,500 days;
# get_history() returns the history of a real coin in this form
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2020-01-01") + 0:1499,
  close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
)
analysis <- compute_volatility_analysis(history = history)
analysis$month$level
#> [1] "normal"
analysis$recent$days
#>         date return_pct    garch_z one_in_days volume volume_ratio volume_one_in_days
#> 1 2024-02-07  -3.662345 -1.1903364    8.559009     NA           NA                 NA
#> 2 2024-02-08  -2.698694 -0.8705561    5.213117     NA           NA                 NA
analysis$forecast$days
#>         date    sigma      low   low_50   median  high_50     high
#> 1 2024-02-09 3.112540 63.40967 66.00045 67.39951 68.82824 71.64040
#> 2 2024-02-10 3.112541 61.78822 65.41880 67.37824 69.40709 73.48642
#> 3 2024-02-11 3.112543 60.61476 64.91823 67.37067 69.85874 74.87946
#> 4 2024-02-12 3.112545 59.63460 64.57097 67.34877 70.23356 76.06900
#> 5 2024-02-13 3.112546 58.76701 64.24266 67.33721 70.57685 77.18007
#> 6 2024-02-14 3.112548 57.98800 63.94435 67.33170 70.86484 78.21412
#> 7 2024-02-15 3.112550 57.26461 63.65147 67.30074 71.12139 79.14350
generate_volatility_text(analysis = analysis)
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: normal"
#> 
#> $month$points
#> [1] "53.3% a year, against 58.2% in the year before and a median of 58.2% for all 30-day periods since 2020: the 27th percentile."            
#> [2] "No significant difference from the year before (variance ratio 0.84, p = 0.71 and 0.65)."                                                
#> [3] "The largest day, 12 Jan (−5.68%), was 1.9 standard deviations of the year before: common, as days that large come about 20 times a year."
#> [4] "The return of the 30 days, −7.5%, is in the 35th percentile of all 30-day periods: an ordinary month."                                   
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −6.3% together, a normal fall"
#> 
#> $recent$points
#> [1] "Day by day: 7 Feb −3.66%, 8 Feb −2.70%."                                                                                                                
#> [2] "Since 2020, 2-day moves this large came about 26 times a year (the 7th percentile)."                                                                    
#> [3] "Against the volatility of the year before, the move is −1.5 standard deviations, which came about 27 times a year."                                     
#> [4] "A GARCH model fitted to the 4 years before saw −1.2 and −0.9 standard deviations (−1.5 together), given the volatility it expected: about 1 in 14 days."
#> [5] "The most extreme single day, 7 Feb (−3.66%), was −1.2 standard deviations: a normal fall, about 1 in 9 days (about 43 times a year)."                   
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 9 Feb (95% range): −5.9% to +6.3%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 15 Feb (95% range): −15.1% to +17.4%, a close between $57.26 and $79.14."                                       
#> [2] "The model expects the volatility on 9 Feb to be close to its long-run level of the last 4 years."                                        
#> [3] "Value at risk: on 1 day in 20, the loss on 9 Feb would exceed 5.0%, and average 6.2% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 4.3%, and 5.7% on average."                                                         
#> [5] "Check: losses beyond the model's daily VaR came on 11 of the last 365 days (3.0%), in line with the 5% expected (Kupiec test p = 0.061)."
#> 
#> 
# the volatility of the last week, and the move of the last day
week <- compute_volatility_analysis(
  history = history,
  month_days = 7,
  recent_days = 1
)
generate_volatility_text(analysis = week)$month$headline
#> [1] "Volatility of the last 7 days: elevated"
```
