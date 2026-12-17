# Compute the minutes since a time

Computes the number of minutes from a time until now.

## Usage

``` r
compute_minutes_since(time)
```

## Arguments

- time:

  POSIXct time

## Value

number of minutes from `time` until now

## Examples

``` r
golemcrypto:::compute_minutes_since(time = Sys.time() - 90)
#> [1] 1.5
```
