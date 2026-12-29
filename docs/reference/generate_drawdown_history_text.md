# Write the falls of the history in words

Builds the sentences about the deepest fall, the typical fall and the
days under the high of a coin's history.

## Usage

``` r
generate_drawdown_history_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)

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
golemcrypto:::generate_drawdown_history_text(
  analysis = compute_drawdown_analysis(history = history)
)
#> $headline
#> [1] "Since 1 Jan 2023: 2 falls of 20% or more"
#> 
#> $points
#> [1] "The deepest: −69.6%, from $182.55 on 22 Dec 2023 to $55.41 on 15 Oct 2025; it has not gotten back to the high yet."
#> [2] "Of its 1,096 days, 68% closed 20% or more below the high so far, and 31 days set a new all-time high."             
#> 
```
