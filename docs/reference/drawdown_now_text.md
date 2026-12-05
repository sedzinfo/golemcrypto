# The current fall in words

The current fall in words

## Usage

``` r
drawdown_now_text(analysis)
```

## Arguments

- analysis:

  The result of
  [`drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md).

## Value

A list with a `headline` and `points`.

## Examples

``` r
btc <- get_history("Bitcoin (BTC)", as.Date("2013-04-29"))
golemcrypto:::drawdown_now_text(drawdown_analysis(btc))
#> $headline
#> [1] "Now: −63.6% from the all-time high, in its 4th deepest fall"
#> 
#> $points
#> [1] "The all-time high: $124,753 on 6 Oct 2025, 424 days ago. The lowest close since: $45,358 on 4 Dec 2026, −63.6%."                                                                                                    
#> [2] "Back to the high takes a rise of +175.0% from the last close of $45,358."                                                                                                                                           
#> [3] "Earlier falls as deep as −63.6% or deeper: 3. They got back to their high 847 to 1,127 days (median 1,080) after the peak, and 469 to 721 days (median 716) after the trough. This fall has lasted 424 days so far."
#> 
```
