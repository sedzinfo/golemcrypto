# Compute the drawdown of prices

Computes how far each close is below the highest close up to that day,
the all-time high so far, in percent.

## Usage

``` r
compute_drawdown(close)
```

## Arguments

- close:

  numeric vector of close prices, sorted by date

## Value

numeric vector as long as `close`, from -100 to 0

## Details

The value is 0 on a new high and -50 at half of it: \$\$D_t = 100 \cdot
\left( \frac{P_t}{\max\_{s \le t} P_s} - 1 \right)\$\$

## Examples

``` r
compute_drawdown(close = c(100, 120, 90, 130, 65))
#> [1]   0   0 -25   0 -50
```
