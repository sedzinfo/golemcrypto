# Set up the 'CoinMarketCap' API key

Checks that there is a key and passes it to 'coinmarketcapr', which also
sets the address of the API.

## Usage

``` r
set_api_key(api_key = Sys.getenv("COINMARKETCAP_APIKEY"))
```

## Arguments

- api_key:

  'CoinMarketCap' API key, by default the `COINMARKETCAP_APIKEY`
  environment variable

## Value

the key, invisibly

## Examples

``` r
# stops with a message when there is no key
try(golemcrypto:::set_api_key())
#> Error : A CoinMarketCap API key is needed. Set COINMARKETCAP_APIKEY in your .Renviron or pass it as api_key, see the README.
```
