# Write the drawdown analysis in words

Builds sentences from the numbers of
[`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md),
for the Drawdowns tab.

## Usage

``` r
generate_drawdown_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)

## Value

list with `now` and `history`, each with a `headline` and `points`, a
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
generate_drawdown_text(
  analysis = compute_drawdown_analysis(history = history)
)
#> $now
#> $now$headline
#> [1] "Now: −65.1% from the all-time high, in its deepest fall ever"
#> 
#> $now$points
#> [1] "The all-time high: $182.55 on 22 Dec 2023, 740 days ago. The lowest close since: $55.41 on 15 Oct 2025, −69.6%."
#> [2] "Back to the high takes a rise of +186.8% from the last close of $63.65."                                        
#> [3] "No earlier fall went as deep as −69.6%."                                                                        
#> 
#> 
#> $history
#> $history$headline
#> [1] "Since 1 Jan 2023: 2 falls of 20% or more"
#> 
#> $history$points
#> [1] "The deepest: −69.6%, from $182.55 on 22 Dec 2023 to $55.41 on 15 Oct 2025; it has not gotten back to the high yet."
#> [2] "Of its 1,096 days, 68% closed 20% or more below the high so far, and 31 days set a new all-time high."             
#> 
#> 
```
