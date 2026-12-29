# Write the seasonality analysis in words

Builds sentences from the numbers of
[`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md),
for the Seasonality tab: the best and the worst group, or for a calendar
effect its two groups, and whether the differences between the groups
could be chance.

## Usage

``` r
generate_seasonality_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)

## Value

list with `groups` and `chance`, each with a `headline` and `points`, a
character vector of sentences

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
generate_seasonality_text(
  analysis = compute_seasonality_analysis(history = history, period = "day")
)
#> $groups
#> $groups$headline
#> [1] "Best day: Thursday, mean +0.44%; worst: Wednesday, −0.32%"
#> 
#> $groups$points
#> [1] "Thursday: mean +0.44%, median +0.47%, up 87 of 156 times (56%)."          "Wednesday: mean −0.32%, median −0.40%, up 69 of 157 times (44%)."        
#> [3] "All 1,095 days together: mean +0.01%, median −0.08%, up 48% of the time."
#> 
#> 
#> $chance
#> $chance$headline
#> [1] "The differences between the days of the week could well be chance (p = 0.14)"
#> 
#> $chance$points
#> [1] "A Kruskal-Wallis test asks whether the returns of the days of the week could all come from the same distribution: p = 0.14, so differences as large as these would turn up in about 14% of histories in which they did not matter."
#> [2] "The returns run from 2 Jan 2023 to 31 Dec 2025: 1,095 days, 156 to 157 per group."                                                                                                                                                 
#> [3] "With 7 days of the week to pick from, the best one looks good partly by luck, and a pattern of the past need not hold: the crypto market has changed a lot since 2013."                                                            
#> 
#> 
```
