# Compute the groups of a seasonality analysis as a table

Computes the table behind the CSV button of the Seasonality tab.

## Usage

``` r
compute_seasonality_groups(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)

## Value

the `groups` of the analysis, with the period in front and the group
column named after the period, such as `month`

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
golemcrypto:::compute_seasonality_groups(
  analysis = compute_seasonality_analysis(
    history = history,
    period = "month"
  )
)
#>    month returns   mean_pct median_pct    up_pct    best_pct   worst_pct
#> 1    Jan       2  -2.838376  -2.838376   0.00000  -1.9521293  -3.7246221
#> 2    Feb       3   9.785097   8.631190 100.00000  13.4367624   7.2873377
#> 3    Mar       3 -12.080873 -16.353412  33.33333   9.9877262 -29.8769319
#> 4    Apr       3  18.941707  21.077401 100.00000  25.0094315  10.7382902
#> 5    May       3 -17.834478 -17.058443   0.00000 -11.7578238 -24.6871670
#> 6    Jun       3   9.462796  11.342280  66.66667  17.6868862  -0.6407773
#> 7    Jul       3   8.880497  11.046073  66.66667  16.7173152  -1.1218978
#> 8    Aug       3  -6.272234  -3.115910   0.00000  -0.6649381 -15.0358547
#> 9    Sep       3  -5.700876  -5.679658   0.00000  -1.9608314  -9.4621388
#> 10   Oct       3  -8.844692 -22.876971  33.33333  20.6378727 -24.2949772
#> 11   Nov       3   5.944941  13.419058  66.66667  27.1729420 -22.7571752
#> 12   Dec       3  -5.064084  -4.692561  33.33333   1.7316658 -12.2313566
```
