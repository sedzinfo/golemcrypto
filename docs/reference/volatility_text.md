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
#> [1] "71.8% a year, against 44.4% in the year before and a median of 55.7% for all 30-day periods since 2013: the 72nd percentile."                                                            
#> [2] "Its variance is 2.6 times that of the year before (F test p = 0.00002), but the robust Fligner test finds no difference (p = 0.081): a few very large days, not a rougher month overall."
#> [3] "The largest day, 4 Dec (−14.03%), was 6.5 standard deviations of the year before: rare, as days that large come about once every 4.2 years."                                             
#> [4] "The return of the 30 days, −43.4%, is in the 1st percentile of all 30-day periods: one of the most extreme months."                                                                      
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −18.5% together, an unusual fall"
#> 
#> $recent$points
#> [1] "Day by day: 4 Dec −14.03%, 5 Dec −5.16%."                                                                                                                                                   
#> [2] "Since 2013, 2-day moves this large came about 1.6 times a year (the 0th percentile)."                                                                                                       
#> [3] "Against the volatility of the year before, the move is −6.1 standard deviations, which came about once every 2.1 years."                                                                    
#> [4] "A GARCH model fitted to the 4 years before saw −4.0 and −1.0 standard deviations (−3.1 together), given the volatility it expected: about 1 in 155 days."                                   
#> [5] "The most extreme single day, 4 Dec (−14.03%), was −4.0 standard deviations: an unusual fall, about 1 in 319 days (about 1.1 times a year)."                                                 
#> [6] "Volume: 4 Dec $95.9bn and 5 Dec $84.4bn, 3.1 and 2.7 times the median of the 30 days before; 4 Dec is unusual for the coin, as volume that far above its month came about 6.0 times a year."
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 6 Dec (95% range): −9.5% to +10.5%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 12 Dec (95% range): −23.3% to +31.3%, a close between $32,996 and $56,492."                                               
#> [2] "The model expects the volatility on 6 Dec to be 10% below its long-run level of the last 4 years: it should rise towards it, half-way in 138 days."
#> [3] "Value at risk: on 1 day in 20, the loss on 6 Dec would exceed 7.1%, and average 11.2% on those days (the 95% VaR and expected shortfall)."         
#> [4] "In the last year, the worst 5% of days lost at least 3.6%, and 6.1% on average."                                                                   
#> [5] "Check: losses beyond the model's daily VaR came on 19 of the last 365 days (5.2%), in line with the 5% expected (Kupiec test p = 0.86)."           
#> 
#> 
```
