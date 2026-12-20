# Get the latest market listings

Returns the listings of the coins by market cap, with their price,
volume, price changes from 24 hours to 90 days, market cap and dominance
in USD.

## Usage

``` r
get_listings()
```

## Value

list with `data`, a data frame with one row per coin sorted by market
cap, and `time`, when it was downloaded (both `NULL` until a download
works), and `problem`, `NULL` when the last download worked and
otherwise a sentence on why it failed

## Details

The listings are downloaded again when they are older than 10 minutes,
and the download is shared by all sessions and app runs in the same R
process, so the API is called at most once in that time.

The listings need a 'CoinMarketCap' API key in the
`COINMARKETCAP_APIKEY` environment variable, see the README. A failed
download, for example when the key has used up its credits, is tried
again after 10 minutes. Until then the previous listings and their time
are kept, so the time stays truthful, and `problem` tells the visitors
of the app why, see
[`generate_listings_problem()`](https://sedzinfo.github.io/golemcrypto/reference/generate_listings_problem.md).

## Examples

``` r
# without a working key the listings stay empty and `problem` says why
listings <- get_listings()
#> get_crypto_listings failed: A CoinMarketCap API key is needed. Set COINMARKETCAP_APIKEY in your .Renviron or pass it as api_key, see the README.
listings$time
#> NULL
head(listings$data)
#> NULL
```
