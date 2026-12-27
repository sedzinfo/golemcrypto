# Compute the falls of a drawdown analysis as a table

Computes the table behind the CSV button of the Drawdowns tab.

## Usage

``` r
compute_drawdown_falls(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)

## Value

the `episodes` of the analysis, with the depth renamed `fall_pct`

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
head(golemcrypto:::compute_drawdown_falls(
  analysis = compute_drawdown_analysis(history = history)
))
#>   rank  peak_date peak_price trough_date trough_price  fall_pct days_to_trough recovery_date days_to_recover days_total ongoing
#> 1    1 2023-12-22   182.5464  2025-10-15     55.40858 -69.64686            663          <NA>              NA        740    TRUE
#> 2    2 2023-04-23   155.4188  2023-06-08     96.69682 -37.78306             46    2023-11-03             148        194   FALSE
```
