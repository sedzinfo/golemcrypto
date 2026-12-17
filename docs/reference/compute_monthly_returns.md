# Compute monthly returns of a coin

Computes each month's return as its last close relative to the last
close of the month before, in percent.

## Usage

``` r
compute_monthly_returns(history)
```

## Arguments

- history:

  price history of one coin from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  with `timestamp` and `close` columns, sorted by date

## Value

year by month matrix of returns in percent, rounded to 2 decimals, with
the years as row names and `month.abb` as column names

## Details

The first month, and the months still to come, are `NA`. With \\C_m\\
the last close of month \\m\\, the return is \$\$r_m = 100 \cdot \left(
\frac{C_m}{C\_{m-1}} - 1 \right)\$\$

## Examples

``` r
history <- data.frame(
  timestamp = as.Date(c("2024-01-31", "2024-02-29", "2024-03-31")),
  close = c(100, 110, 121)
)
compute_monthly_returns(history = history)
#>      Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec
#> 2024  NA  10  10  NA  NA  NA  NA  NA  NA  NA  NA  NA
```
