# Get the downloads kept between R sessions

Gets the cache that keeps the price histories and the list of coins on
disk.

## Usage

``` r
get_disk_cache()
```

## Value

[`cachem::cache_disk()`](https://cachem.r-lib.org/reference/cache_disk.html)
object

## Details

The downloads survive R restarts: by default they are in the cache
folder of the package from
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html), or in the
folder set with `options(crypto.cache_dir = )`. Delete the folder to
start over.

## Examples

``` r
old <- options(crypto.cache_dir = tempfile("crypto-cache-"))
golemcrypto:::get_disk_cache()$keys()
#> character(0)
options(old)
```
