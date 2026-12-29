# Name the volatility level from its percentile

Names a volatility by where it falls among the coin's past periods of
the same length.

## Usage

``` r
generate_volatility_level(percentile)
```

## Arguments

- percentile:

  where the volatility falls among all the coin's past periods of the
  same length, from 0 to 100

## Value

"normal" below the 60th percentile, "elevated" to the 85th, "high" to
the 95th and "extreme" above it

## Examples

``` r
golemcrypto:::generate_volatility_level(percentile = c(40, 70, 90, 99))
#> [1] "normal"   "elevated" "high"     "extreme" 
```
