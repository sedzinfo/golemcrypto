# The seasonality analysis in words

Sentences built from the numbers of
[`seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md),
for the Seasonality tab: the best and the worst group, or for a calendar
effect its two groups, and whether the differences between the groups
could be chance.

## Usage

``` r
seasonality_text(analysis)
```

## Arguments

- analysis:

  The result of
  [`seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_analysis.md).

## Value

A list with `groups` and `chance`, each with a `headline` and `points`,
a character vector of sentences.

## Examples

``` r
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
seasonality_text(analysis = seasonality_analysis(history = btc, period = "day"))
#> $groups
#> $groups$headline
#> [1] "Best day: Monday, mean +0.55%; worst: Thursday, −0.05%"
#> 
#> $groups$points
#> [1] "Monday: mean +0.55%, median +0.22%, up 381 of 709 times (54%)."           "Thursday: mean −0.05%, median −0.07%, up 347 of 710 times (49%)."        
#> [3] "All 4,968 days together: mean +0.18%, median +0.10%, up 52% of the time."
#> 
#> 
#> $chance
#> $chance$headline
#> [1] "The differences between the days of the week could well be chance (p = 0.21)"
#> 
#> $chance$points
#> [1] "A Kruskal-Wallis test asks whether the returns of the days of the week could all come from the same distribution: p = 0.21, so differences as large as these would turn up in about 21% of histories in which they did not matter."
#> [2] "The returns run from 30 Apr 2013 to 5 Dec 2026: 4,968 days, 709 to 710 per group."                                                                                                                                                 
#> [3] "With 7 days of the week to pick from, the best one looks good partly by luck, and a pattern of the past need not hold: the crypto market has changed a lot since 2013."                                                            
#> 
#> 
```
