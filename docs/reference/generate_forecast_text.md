# Describe the forecast and the value at risk in words

Builds the third card of the Volatility tab, see
[`generate_volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/generate_volatility_text.md).

## Usage

``` r
generate_forecast_text(analysis, p_text)
```

## Arguments

- analysis:

  result of
  [`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)

- p_text:

  function that formats a p-value

## Value

list with a `headline` and `points`, a character vector of sentences

## Examples

``` r
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2020-01-01") + 0:1499,
  close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
)
analysis <- compute_volatility_analysis(history = history)
golemcrypto:::generate_forecast_text(analysis = analysis, p_text = format)
#> $headline
#> [1] "Expected move on 9 Feb (95% range): −5.9% to +6.3%"
#> 
#> $points
#> [1] "Over the next 7 days, to 15 Feb (95% range): −15.1% to +17.4%, a close between $57.26 and $79.14."                                            
#> [2] "The model expects the volatility on 9 Feb to be close to its long-run level of the last 4 years."                                             
#> [3] "Value at risk: on 1 day in 20, the loss on 9 Feb would exceed 5.0%, and average 6.2% on those days (the 95% VaR and expected shortfall)."     
#> [4] "In the last year, the worst 5% of days lost at least 4.3%, and 5.7% on average."                                                              
#> [5] "Check: losses beyond the model's daily VaR came on 11 of the last 365 days (3.0%), in line with the 5% expected (Kupiec test p = 0.06090363)."
#> 
```
