# Keep a downloaded price history on disk

Keeps a downloaded price history in the disk cache.

## Usage

``` r
keep_history(key, history, from)
```

## Arguments

- key:

  key of the coin in
  [`get_disk_cache()`](https://sedzinfo.github.io/golemcrypto/reference/get_disk_cache.md)

- history:

  price history of the coin, or `NULL` when the download failed

- from:

  date of the first day asked for, which can be earlier than the first
  day of the coin

## Value

list with the `history`, `from` and the `time` of the download, or
`NULL` when `history` is `NULL`

## Details

A history with missing days (see
[`has_gaps()`](https://sedzinfo.github.io/golemcrypto/reference/has_gaps.md))
is returned but not kept, so the next call downloads it again.

## Examples

``` r
# a history with a few days, kept in a temporary cache
old <- options(crypto.cache_dir = tempfile("crypto-cache-"))
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2024-01-01") + 0:2,
  close = c(10, 11, 12)
)
golemcrypto:::keep_history(
  key = "history_1",
  history = history,
  from = as.Date("2024-01-01")
)
#> $history
#>   name_symbol  timestamp close
#> 1   Alpha (A) 2024-01-01    10
#> 2   Alpha (A) 2024-01-02    11
#> 3   Alpha (A) 2024-01-03    12
#> 
#> $from
#> [1] "2024-01-01"
#> 
#> $time
#> [1] "2026-12-27 17:03:16 EET"
#> 
options(old)
```
