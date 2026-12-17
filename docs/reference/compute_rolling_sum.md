# Compute rolling sums and standard deviations

Computes the sum and the standard deviation of right-aligned windows of
a vector.

## Usage

``` r
compute_rolling_sum(x, width)

compute_rolling_sd(x, width)
```

## Arguments

- x:

  numeric vector without `NA`

- width:

  number of days in each window

## Value

numeric vector as long as `x`

## Details

The value of day \\t\\ covers days \\t - w + 1\\ to \\t\\, where \\w\\
is `width`, and the first `width - 1` days are `NA`. The sum is \$\$S_t
= \sum\_{i = t - w + 1}^{t} x_i\$\$ and the standard deviation is the
sample standard deviation of the window, \$\$s_t = \sqrt{\frac{1}{w - 1}
\sum\_{i = t - w + 1}^{t} (x_i - \bar{x}\_t)^2}\$\$ where \\\bar{x}\_t =
S_t / w\\. Both are computed from cumulative sums, so a long history
takes no time.

## Examples

``` r
golemcrypto:::compute_rolling_sum(x = 1:5, width = 2)
#> [1] NA  3  5  7  9
golemcrypto:::compute_rolling_sd(x = c(1, 3, 2, 5, 4), width = 3)
#> [1]       NA       NA 1.000000 1.527525 1.527525
golemcrypto:::compute_rolling_sd(x = c(2, 4, 3, 8, 5, 6), width = 4)
#> [1]       NA       NA       NA 2.629956 2.160247 2.081666
```
