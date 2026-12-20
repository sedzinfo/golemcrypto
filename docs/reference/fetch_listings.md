# Download the latest market listings

Calls the 'CoinMarketCap' API with the key from
[`set_api_key()`](https://sedzinfo.github.io/golemcrypto/reference/set_api_key.md).

## Usage

``` r
fetch_listings()
```

## Value

data frame with one row per coin, sorted by market cap, with a
`name_symbol` label and the USD price, volume, price change, market cap
and dominance columns shown in the app

## Examples

``` r
# needs an API key and an internet connection
listings <- try(golemcrypto:::fetch_listings())
#> Error : A CoinMarketCap API key is needed. Set COINMARKETCAP_APIKEY in your .Renviron or pass it as api_key, see the README.
if (!inherits(listings, "try-error")) head(listings)
```
