# Write the best and the worst group in words

Builds the sentences about the best and the worst group by the mean
return.

## Usage

``` r
generate_seasonality_groups_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)

## Value

list with a `headline` and `points`

## Details

The groups compared are those with at least half the returns of the
largest group: week 53, which only some years have, would otherwise
often come first or last by luck. A calendar effect gives both of its
groups, however few the returns of the effect, and how the effect is
defined.

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
analysis <- compute_seasonality_analysis(history = history, period = "month")
golemcrypto:::generate_seasonality_groups_text(analysis = analysis)
#> $headline
#> [1] "Best month: April, mean +18.9%; worst: May, −17.8%"
#> 
#> $points
#> [1] "April: mean +18.9%, median +21.1%, up 3 of 3 times (100%)."            "May: mean −17.8%, median −17.1%, up 0 of 3 times (0%)."               
#> [3] "All 35 months together: mean −0.4%, median −1.1%, up 43% of the time."
#> 
```
