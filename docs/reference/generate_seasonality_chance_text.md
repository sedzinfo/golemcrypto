# Write whether the differences could be chance

Builds the sentences about the Kruskal-Wallis test of the differences
between the groups.

## Usage

``` r
generate_seasonality_chance_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)

## Value

list with a `headline` and `points`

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
golemcrypto:::generate_seasonality_chance_text(analysis = analysis)
#> $headline
#> [1] "The differences between the months could well be chance (p = 0.091)"
#> 
#> $points
#> [1] "A Kruskal-Wallis test asks whether the returns of the months could all come from the same distribution: p = 0.091, so differences as large as these would turn up in about 9% of histories in which they did not matter."
#> [2] "The returns run from 1 Feb 2023 to 31 Dec 2025: 35 months, 2 to 3 per group."                                                                                                                                            
#> [3] "With 12 months to pick from, the best one looks good partly by luck, and a pattern of the past need not hold: the crypto market has changed a lot since 2013."                                                           
#> 
```
