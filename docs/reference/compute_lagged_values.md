# Compute a vector shifted later by some days

Computes a vector shifted later by some days, filling the start with
`NA`.

## Usage

``` r
compute_lagged_values(x, days)
```

## Arguments

- x:

  vector

- days:

  number of days

## Value

`x` without its last `days` values, after `days` `NA`s, so that day t
holds the value of day t - days

## Details

Day \\t\\ holds the value of day \\t - d\\, where \\d\\ is `days`:
\$\$y_t = x\_{t - d}\$\$

## Examples

``` r
golemcrypto:::compute_lagged_values(x = 1:5, days = 2)
#> [1] NA NA  1  2  3
```
