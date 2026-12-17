# Compute the relative strength index of prices

Computes J. Welles Wilder's RSI, from 0 to 100: the share of the average
daily rise in the average daily move.

## Usage

``` r
compute_rsi(close, days = 14)
```

## Arguments

- close:

  numeric vector of close prices, sorted by date

- days:

  number of days of the averages, 14 by default

## Value

numeric vector as long as `close`, `NA` for the first `days` days, 100
when the coin only rose and 50 when it did not move

## Details

The first averages are the means of the rises and the falls of the first
`days` days; after that each day counts for `1 / days` of the average
and the day before for the rest, as Wilder smoothed them. Traders read
above 70 as overbought, a run up that may pause, and below 30 as
oversold. With the rise \\u_t = \max(P_t - P\_{t-1}, 0)\\ and the fall
\\d_t = \max(P\_{t-1} - P_t, 0)\\, and \\U_t\\ and \\D_t\\ their
smoothed averages over \\n\\ days, so that \\U_t = \frac{(n - 1)
U\_{t-1} + u_t}{n}\\ and the same for \\D_t\\, \$\$\mathrm{RSI}\_t =
100 - \frac{100}{1 + U_t / D_t}\$\$

## Examples

``` r
compute_rsi(close = c(100, 101, 102, 101, 103, 104, 103, 105), days = 3)
#> [1]       NA       NA       NA 66.66667 83.33333 87.87879 62.36559 79.88506
```
