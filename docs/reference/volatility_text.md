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
btc <- get_history(labels = "Bitcoin (BTC)", start_date = as.Date("2013-04-29"))
volatility_text(analysis = volatility_analysis(history = btc))
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: elevated"
#> 
#> $month$points
#> [1] "86.3% a year, against 44.5% in the year before and a median of 55.7% for all 30-day periods since 2013: the 83rd percentile."               
#> [2] "Its variance is 3.8 times that of the year before, significant in both tests: the whole month was rougher."                                 
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."
#> [4] "The return of the 30 days, −30.3%, is in the 3rd percentile of all 30-day periods: one of the most extreme months."                         
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: +1.4% together, a normal rise"
#> 
#> $recent$points
#> [1] "Day by day: 12 Dec +1.43%, 13 Dec −0.03%."                                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about 127 times a year (the 65th percentile)."                                                                                                                        
#> [3] "Against the volatility of the year before, the move is +0.4 standard deviations, which came about 107 times a year."                                                                                          
#> [4] "A GARCH model fitted to the 4 years before saw +0.3 and 0.0 standard deviations (+0.2 together), given the volatility it expected: about 1 in 3 days. The days went opposite ways, so they partly cancel out."
#> [5] "The most extreme single day, 12 Dec (+1.43%), was +0.3 standard deviations: a normal rise, about 1 in 3 days (about 127 times a year)."                                                                       
#> [6] "Volume: 12 Dec $16.3bn and 13 Dec $15.3bn, 0.5 and 0.5 times the median of the 30 days before; 13 Dec is unusual for the coin, as volume that far below its month came about 8.7 times a year."               
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 14 Dec (95% range): −8.8% to +9.7%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 20 Dec (95% range): −21.5% to +27.8%, a close between $37,367 and $60,794."                                       
#> [2] "The model expects the volatility on 14 Dec to be close to its long-run level of the last 4 years."                                         
#> [3] "Value at risk: on 1 day in 20, the loss on 14 Dec would exceed 6.6%, and average 10.4% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 3.8%, and 6.3% on average."                                                           
#> [5] "Check: losses beyond the model's daily VaR came on 20 of the last 365 days (5.5%), in line with the 5% expected (Kupiec test p = 0.68)."   
#> 
#> 
```
