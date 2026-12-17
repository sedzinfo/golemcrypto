# Get the information of the API key from 'CoinMarketCap'

Gets from the key/info endpoint, which uses no credits, the plan of the
key from
[`set_api_key()`](https://sedzinfo.github.io/golemcrypto/reference/set_api_key.md)
and the credits it has used and has left.

## Usage

``` r
get_key_info()
```

## Value

answer as a list with `status` and, for a valid key, `data`, or `NULL`
when 'CoinMarketCap' cannot be reached

## Examples

``` r
# needs an internet connection; without a valid key the answer has no data
try(golemcrypto:::get_key_info()$data$usage$current_month)
#> $credits_used
#> [1] 98
#> 
#> $credits_left
#> [1] 14902
#> 
```
