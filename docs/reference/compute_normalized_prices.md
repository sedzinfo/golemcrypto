# Normalize close prices to 100

Divides the close of each coin by its first close on or after the date
by which all of them have started, times 100.

## Usage

``` r
compute_normalized_prices(history)
```

## Arguments

- history:

  price history from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  with `name_symbol`, `timestamp` and `close` columns, sorted by coin
  and date

## Value

`history` from the first common date on, with an `index` column

## Details

Every coin starts at 100 on its first close in that period, so their
lines can be compared directly: 150 means the price rose by half since
then. With \\P\_{c,t}\\ the close of coin \\c\\ on day \\t\\, the index
is \$\$I\_{c,t} = 100 \cdot \frac{P\_{c,t}}{P\_{c,t_c}}, \quad t \ge t_c
= \min \\ t \ge t_0 : P\_{c,t} \text{ exists} \\, \quad t_0 = \max_c
\min \\ t : P\_{c,t} \text{ exists} \\\$\$ where \\t_0\\ is the date by
which all coins have started, and \\t_c\\ the first day of coin \\c\\
from then on: later than \\t_0\\ when coin \\c\\ has no close on
\\t_0\\.

## Examples

``` r
history <- data.frame(
  name_symbol = rep(c("Alpha (A)", "Beta (B)"), each = 3),
  timestamp = rep(as.Date("2024-01-01") + 0:2, 2),
  close = c(10, 11, 12, 200, 180, 220)
)
compute_normalized_prices(history = history)
#>   name_symbol  timestamp close index
#> 1   Alpha (A) 2024-01-01    10   100
#> 2   Alpha (A) 2024-01-02    11   110
#> 3   Alpha (A) 2024-01-03    12   120
#> 4    Beta (B) 2024-01-01   200   100
#> 5    Beta (B) 2024-01-02   180    90
#> 6    Beta (B) 2024-01-03   220   110
```
