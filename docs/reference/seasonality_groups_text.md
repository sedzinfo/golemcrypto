# The best and the worst group in words

By the mean return, among the groups with at least half the returns of
the largest group: week 53, which only some years have, would otherwise
often come first or last by luck. A calendar effect gives both of its
groups, however few the returns of the effect, and how the effect is
defined.

## Usage

``` r
seasonality_groups_text(analysis)
```

## Arguments

- analysis:

  The result of
  [`seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md).

## Value

A list with a `headline` and `points`.

## Examples

``` r
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
analysis <- seasonality_analysis(history = btc, period = "month")
golemcrypto:::seasonality_groups_text(analysis = analysis)
#> $headline
#> [1] "Best month: November, mean +37.2%; worst: September, −2.5%"
#> 
#> $points
#> [1] "November: mean +37.2%, median +7.6%, up 8 of 14 times (57%)."           "September: mean −2.5%, median −2.4%, up 6 of 14 times (43%)."          
#> [3] "All 163 months together: mean +7.5%, median +2.6%, up 54% of the time."
#> 
```
