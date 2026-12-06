# The drawdown analysis in words

Sentences built from the numbers of
[`drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md),
for the Drawdowns tab.

## Usage

``` r
drawdown_text(analysis)
```

## Arguments

- analysis:

  The result of
  [`drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_analysis.md).

## Value

A list with `now` and `history`, each with a `headline` and `points`, a
character vector of sentences.

## Examples

``` r
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
drawdown_text(analysis = drawdown_analysis(history = btc))
#> $now
#> $now$headline
#> [1] "Now: −65.5% from the all-time high, in its 4th deepest fall"
#> 
#> $now$points
#> [1] "The all-time high: $124,753 on 6 Oct 2025, 425 days ago. The lowest close since: $43,018 on 5 Dec 2026, −65.5%."                                                                                                    
#> [2] "Back to the high takes a rise of +190.0% from the last close of $43,018."                                                                                                                                           
#> [3] "Earlier falls as deep as −65.5% or deeper: 3. They got back to their high 847 to 1,127 days (median 1,080) after the peak, and 469 to 721 days (median 716) after the trough. This fall has lasted 425 days so far."
#> 
#> 
#> $history
#> $history$headline
#> [1] "Since 29 Apr 2013: 15 falls of 20% or more"
#> 
#> $history$points
#> [1] "The deepest: −84.5%, from $1,151 on 4 Dec 2013 to $178.10 on 14 Jan 2015; the price was back at the high on 4 Jan 2017, 1,127 days after the peak."
#> [2] "The median fall: −34.8%, with the trough 67 days after the peak; the falls that ended got back to the high a median of 86 days after it."          
#> [3] "Of its 4,969 days, 75% closed 20% or more below the high so far, and 179 days set a new all-time high."                                            
#> 
#> 
```
