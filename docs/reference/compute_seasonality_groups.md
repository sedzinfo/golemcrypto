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
#' golemcrypto:::compute_seasonality_groups(analysis = compute_seasonality_analysis(history = history, period = "month"))
```
