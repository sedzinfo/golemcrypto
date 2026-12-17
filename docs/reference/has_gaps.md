# Check a price history for missing days

Checks whether a day is missing between the first and the last day of
any coin.

## Usage

``` r
has_gaps(history)
```

## Arguments

- history:

  price history from
  [`download_history()`](https://sedzinfo.github.io/golemcrypto/reference/download_history.md),
  sorted by coin and date

## Value

`TRUE` when a day is missing between the first and the last day of any
coin

## Details

When 'CoinMarketCap' blocks the same request twice, crypto2 leaves its
400 days out of the download, which shows as a gap in the dates of a
coin.

## Examples

``` r
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date(c("2024-01-01", "2024-01-02", "2024-01-05"))
)
golemcrypto:::has_gaps(history = history)
#> [1] TRUE
```
