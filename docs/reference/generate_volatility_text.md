# Describe a volatility analysis in words

Builds sentences from the numbers of
[`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md),
for the Volatility tab.

## Usage

``` r
generate_volatility_text(analysis)
```

## Arguments

- analysis:

  result of
  [`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)

## Value

list with `month`, `recent` and `forecast`, each with a `headline` and
`points`, a character vector of sentences

## Examples

``` r
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2020-01-01") + 0:1499,
  close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
)
analysis <- compute_volatility_analysis(history = history)
generate_volatility_text(analysis = analysis)
#> $month
#> $month$headline
#> [1] "Volatility of the last 30 days: normal"
#> 
#> $month$points
#> [1] "53.3% a year, against 58.2% in the year before and a median of 58.2% for all 30-day periods since 2020: the 27th percentile."            
#> [2] "No significant difference from the year before (variance ratio 0.84, p = 0.71 and 0.65)."                                                
#> [3] "The largest day, 12 Jan (−5.68%), was 1.9 standard deviations of the year before: common, as days that large come about 20 times a year."
#> [4] "The return of the 30 days, −7.5%, is in the 35th percentile of all 30-day periods: an ordinary month."                                   
#> 
#> 
#> $recent
#> $recent$headline
#> [1] "Last 2 days: −6.3% together, a normal fall"
#> 
#> $recent$points
#> [1] "Day by day: 7 Feb −3.66%, 8 Feb −2.70%."                                                                                                                
#> [2] "Since 2020, 2-day moves this large came about 26 times a year (the 7th percentile)."                                                                    
#> [3] "Against the volatility of the year before, the move is −1.5 standard deviations, which came about 27 times a year."                                     
#> [4] "A GARCH model fitted to the 4 years before saw −1.2 and −0.9 standard deviations (−1.5 together), given the volatility it expected: about 1 in 14 days."
#> [5] "The most extreme single day, 7 Feb (−3.66%), was −1.2 standard deviations: a normal fall, about 1 in 9 days (about 43 times a year)."                   
#> 
#> 
#> $forecast
#> $forecast$headline
#> [1] "Expected move on 9 Feb (95% range): −5.9% to +6.3%"
#> 
#> $forecast$points
#> [1] "Over the next 7 days, to 15 Feb (95% range): −15.1% to +17.4%, a close between $57.26 and $79.14."                                       
#> [2] "The model expects the volatility on 9 Feb to be close to its long-run level of the last 4 years."                                        
#> [3] "Value at risk: on 1 day in 20, the loss on 9 Feb would exceed 5.0%, and average 6.2% on those days (the 95% VaR and expected shortfall)."
#> [4] "In the last year, the worst 5% of days lost at least 4.3%, and 5.7% on average."                                                         
#> [5] "Check: losses beyond the model's daily VaR came on 11 of the last 365 days (3.0%), in line with the 5% expected (Kupiec test p = 0.061)."
#> 
#> 
```
