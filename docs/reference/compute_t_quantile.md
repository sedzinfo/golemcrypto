# Compute a quantile of the Student-t distribution scaled to a variance of 1

Computes the quantile of the Student-t distribution, scaled to a
variance of 1, for each probability.

## Usage

``` r
compute_t_quantile(p, nu)
```

## Arguments

- p:

  numeric vector of probabilities

- nu:

  degrees of freedom, above 2

## Value

the quantiles, in standard deviations

## Details

With \\t\_{\nu, p}\\ the quantile of the Student-t distribution with
\\\nu\\ degrees of freedom, the quantile is \$\$q_p = t\_{\nu, p}
\sqrt{\frac{\nu - 2}{\nu}}\$\$

## Examples

``` r
golemcrypto:::compute_t_quantile(p = c(0.025, 0.975), nu = 4)
#> [1] -1.963243  1.963243
```
