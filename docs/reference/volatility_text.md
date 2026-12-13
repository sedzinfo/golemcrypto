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
#> [1] "86.7% a year, against 44.2% in the year before and a median of 55.7% for all 30-day periods since 2013: the 83rd percentile."               
#> [2] "Its variance is 3.8 times that of the year before, significant in both tests: the whole month was rougher."                                 
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."
#> [4] "The return of the 30 days, −36.6%, is in the 1st percentile of all 30-day periods: one of the most extreme months."                         
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −6.9% together, a normal fall"
#> 
#> $recent$points
#> [1] "Day by day: 10 Dec −7.03%, 11 Dec +0.11%."                                                                                                                                                                    
#> [2] "Since 2013, 2-day moves this large came about 22 times a year (the 6th percentile)."                                                                                                                          
#> [3] "Against the volatility of the year before, the move is −2.0 standard deviations, which came about 9.5 times a year."                                                                                          
#> [4] "A GARCH model fitted to the 4 years before saw −1.3 and 0.0 standard deviations (−0.9 together), given the volatility it expected: about 1 in 9 days. The days went opposite ways, so they partly cancel out."
#> [5] "The most extreme single day, 10 Dec (−7.03%), was −1.3 standard deviations: a normal fall, about 1 in 19 days (about 20 times a year)."                                                                       
#> [6] "Volume: 10 Dec $31.0bn and 11 Dec $25.5bn, 0.9 and 0.8 times the median of the 30 days before; 11 Dec is normal for the coin, as volume that far below its month came about 75 times a year."                 
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 12 Dec (95% range): −9.6% to +10.7%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 18 Dec (95% range): −23.7% to +31.1%, a close between $35,822 and $61,521."                                              
#> [2] "The model expects the volatility on 12 Dec to be 6% below its long-run level of the last 4 years: it should rise towards it, half-way in 98 days."
#> [3] "Value at risk: on 1 day in 20, the loss on 12 Dec would exceed 7.2%, and average 11.3% on those days (the 95% VaR and expected shortfall)."       
#> [4] "In the last year, the worst 5% of days lost at least 3.8%, and 6.3% on average."                                                                  
#> [5] "Check: losses beyond the model's daily VaR came on 19 of the last 365 days (5.2%), in line with the 5% expected (Kupiec test p = 0.86)."          
#> 
#> 
```
