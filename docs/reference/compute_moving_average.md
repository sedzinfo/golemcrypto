# Compute the moving average of prices

Computes the simple moving average: each day's value is the mean of the
last `days` closes, that day included.

## Usage

``` r
compute_moving_average(close, days)
```

## Arguments

- close:

  numeric vector of close prices, sorted by date

- days:

  number of days to average, such as 50 or 200

## Value

numeric vector as long as `close`, `NA` for the first `days - 1` days,
and all `NA` when there are fewer than `days` closes, as for a coin
younger than the average

## Details

The first `days - 1` days have none. With \\P_t\\ the close on day \\t\\
and \\n\\ the number of days, \$\$\mathrm{SMA}\_t = \frac{1}{n}
\sum\_{i=0}^{n-1} P\_{t-i}\$\$

## Examples

``` r
compute_moving_average(close = c(1, 2, 3, 4, 5), days = 3)
#> [1] NA NA  2  3  4
```
