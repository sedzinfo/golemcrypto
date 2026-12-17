# Compute the probability of a Student-t move at least this far from 0

Computes, for the Student-t distribution scaled to a variance of 1, as
in
[`compute_garch_fit()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_fit.md),
the probability of a value as low as `z` when `z` is negative, or as
high as `z` when it is positive.

## Usage

``` r
compute_tail_probability(z, nu)
```

## Arguments

- z:

  numeric vector of moves in standard deviations

- nu:

  degrees of freedom, above 2

## Value

numeric vector of probabilities

## Details

With \\F\_\nu\\ the distribution function of the Student-t distribution
with \\\nu\\ degrees of freedom, the probability is \$\$p =
F\_\nu\left(-\|z\| \sqrt{\frac{\nu}{\nu - 2}}\right)\$\$

## Examples

``` r
golemcrypto:::compute_tail_probability(z = c(-4, 2), nu = 4)
#> [1] 0.002406339 0.023710328
```
