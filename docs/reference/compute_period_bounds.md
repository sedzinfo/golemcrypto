# Compute the first and last day of periods

Computes the first and the last day of the period of each date.

## Usage

``` r
compute_period_bounds(date, period)
```

## Arguments

- date:

  dates

- period:

  `"day"`, `"week"`, `"month"`, `"year"` or `"half"`, the halves of the
  year from May to October and from November to April

## Value

list with the `start` and the `end` of the period of each date

## Details

Weeks run from Monday to Sunday, as in ISO 8601. Weekdays are worked out
from the date itself, not from the names of the locale.

## Examples

``` r
golemcrypto:::compute_period_bounds(
  date = as.Date(c("2024-02-14", "2024-12-31")),
  period = "week"
)
#> $start
#> [1] "2024-02-12" "2024-12-30"
#> 
#> $end
#> [1] "2024-02-18" "2025-01-05"
#> 
```
