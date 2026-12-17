# Compute the daily data of a volatility analysis as one table

Computes one table from the `series` of
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)
with the days of its forecast, for the CSV button of the Volatility tab.

## Usage

``` r
compute_volatility_daily(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)

## Value

data frame with a row per day, sorted by date: the columns of `series`,
and the forecast columns `forecast_sigma`, `forecast_low`,
`forecast_low_50`, `forecast_median`, `forecast_high_50` and
`forecast_high`, which are filled on the days ahead only; without a
forecast, `series` alone

## Examples

``` r
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2020-01-01") + 0:1499,
  close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
)
analysis <- compute_volatility_analysis(history = history)
utils::tail(golemcrypto:::compute_volatility_daily(analysis = analysis), 10)
#>            date    close volume return_pct volume_ratio volatility_month garch_sigma    garch_z garch_var forecast_sigma forecast_low forecast_low_50 forecast_median forecast_high_50 forecast_high
#> 1498 2024-02-06 71.92097     NA   5.081992           NA         52.27687    3.112488  1.6010362  5.015098             NA           NA              NA              NA               NA            NA
#> 1499 2024-02-07 69.28697     NA  -3.662345           NA         53.69398    3.112532 -1.1903364  5.015166             NA           NA              NA              NA               NA            NA
#> 1500 2024-02-08 67.41713     NA  -2.698694           NA         53.33129    3.112544 -0.8705561  5.015186             NA           NA              NA              NA               NA            NA
#> 1501 2024-02-09       NA     NA         NA           NA               NA          NA         NA        NA       3.112540     63.40967        66.00045        67.39951         68.82824      71.64040
#> 1502 2024-02-10       NA     NA         NA           NA               NA          NA         NA        NA       3.112541     61.78822        65.41880        67.37824         69.40709      73.48642
#> 1503 2024-02-11       NA     NA         NA           NA               NA          NA         NA        NA       3.112543     60.61476        64.91823        67.37067         69.85874      74.87947
#> 1504 2024-02-12       NA     NA         NA           NA               NA          NA         NA        NA       3.112545     59.63460        64.57097        67.34877         70.23356      76.06900
#> 1505 2024-02-13       NA     NA         NA           NA               NA          NA         NA        NA       3.112546     58.76701        64.24266        67.33721         70.57685      77.18007
#> 1506 2024-02-14       NA     NA         NA           NA               NA          NA         NA        NA       3.112548     57.98800        63.94435        67.33170         70.86484      78.21412
#> 1507 2024-02-15       NA     NA         NA           NA               NA          NA         NA        NA       3.112550     57.26461        63.65147        67.30074         71.12139      79.14350
```
