# List the active coins

Downloads the list of the active coins tracked by 'CoinMarketCap' and
keeps it on disk for a day (see
[`get_disk_cache()`](https://sedzinfo.github.io/golemcrypto/reference/get_disk_cache.md)).

## Usage

``` r
get_coins()
```

## Value

[`crypto2::crypto_list()`](https://www.sebastianstoeckl.com/crypto2/dev/reference/crypto_list.html)
data frame, with a `name_symbol` column

## Details

When the download fails, the kept list is used. The `name_symbol` column
of the result holds the labels, such as "Bitcoin (BTC)", that pick coins
in
[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md).

## Examples

``` r
# the download needs an internet connection
coins <- try(get_coins())
if (!inherits(coins, "try-error")) head(coins$name_symbol)
#> [1] "Bitcoin (BTC)"   "Litecoin (LTC)"  "Namecoin (NMC)"  "Terracoin (TRC)" "Peercoin (PPC)"  "Novacoin (NVC)" 
```
