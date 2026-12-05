# The volatility analysis in words

Sentences built from the numbers of
[`volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md),
for the Volatility tab.

## Usage

``` r
volatility_text(analysis)
```

## Arguments

- analysis:

  The result of
  [`volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_analysis.md).

## Value

A list with `month`, `recent` and `forecast`, each with a `headline` and
`points`, a character vector of sentences.

## Examples

``` r
btc <- get_history("Bitcoin (BTC)", as.Date("2013-04-29"))
volatility_text(volatility_analysis(btc))
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: elevated"
#> 
#> $month$points
#> [1] "72.1% a year, against 44.1% in the year before and a median of 55.7% for all 30-day periods since 2013: the 72nd percentile."                                                             
#> [2] "Its variance is 2.7 times that of the year before (F test p = 0.000013), but the robust Fligner test finds no difference (p = 0.068): a few very large days, not a rougher month overall."
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."                                              
#> [4] "The return of the 30 days, −43.6%, is in the 0th percentile of all 30-day periods: one of the most extreme months."                                                                       
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −22.9% together, a rare fall"
#> 
#> $recent$points
#> [1] "Day by day: 3 Dec −10.37%, 4 Dec −14.03%."                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about once every 1.4 years (the 0th percentile)."                                                                                                     
#> [3] "Against the volatility of the year before, the move is −8.0 standard deviations, which came about once every 12.6 years."                                                                     
#> [4] "A GARCH model fitted to the 4 years before saw −4.5 and −4.0 standard deviations (−5.8 together), given the volatility it expected: about 1 in 977 days."                                     
#> [5] "The most extreme single day, 3 Dec (−10.37%), was −4.5 standard deviations: a rare fall, about 1 in 456 days (about once every 1.2 years)."                                                   
#> [6] "Volume: 3 Dec $137.9bn and 4 Dec $95.9bn, 4.5 and 3.1 times the median of the 30 days before; 3 Dec is rare for the coin, as volume that far above its month came about once every 1.3 years."
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 5 Dec (95% range): −9.5% to +10.6%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 11 Dec (95% range): −23.2% to +30.9%, a close between $34,829 and $59,390."                                      
#> [2] "The model expects the volatility on 5 Dec to be 15% above its long-run level of the last 4 years: it should ease, half-way in 81 days."   
#> [3] "Value at risk: on 1 day in 20, the loss on 5 Dec would exceed 7.1%, and average 11.2% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 3.6%, and 6.0% on average."                                                          
#> [5] "Check: losses beyond the model's daily VaR came on 19 of the last 365 days (5.2%), in line with the 5% expected (Kupiec test p = 0.86)."  
#> 
#> 
```
