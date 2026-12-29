# Write the current fall in words

Builds the sentences about the current fall of a coin from its all-time
high.

## Usage

``` r
generate_drawdown_now_text(analysis)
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
golemcrypto:::generate_drawdown_now_text(
  analysis = compute_drawdown_analysis(history = history)
)
#> $headline
#> [1] "Now: −65.1% from the all-time high, in its deepest fall ever"
#> 
#> $points
#> [1] "The all-time high: $182.55 on 22 Dec 2023, 740 days ago. The lowest close since: $55.41 on 15 Oct 2025, −69.6%."
#> [2] "Back to the high takes a rise of +186.8% from the last close of $63.65."                                        
#> [3] "No earlier fall went as deep as −69.6%."                                                                        
#> 
```
