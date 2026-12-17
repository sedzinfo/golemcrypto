# Compute the value at risk and expected shortfall of a day

Computes, for a day whose log return, in percent, is \\\mu + \sigma z\\
with \\z\\ from the Student-t distribution scaled to a variance of 1,
the loss exceeded with probability `1 - level` and the average loss
beyond it.

## Usage

``` r
compute_garch_risk(mu, sigma, nu, level)
```

## Arguments

- mu, sigma:

  mean and standard deviation of the log return, in percent

- nu:

  degrees of freedom, above 2

- level:

  probability, such as 0.95 for the worst 5% of days

## Value

list with `var` and `es`, in percent

## Details

The loss is the price fall in percent, so it cannot exceed 100: \$\$L(z)
= 100 \left(1 - e^{(\mu + \sigma z) / 100}\right)\$\$ The value at risk
is \\L(q)\\, with \\q\\ the quantile of probability `1 - level` from
[`compute_t_quantile()`](https://sedzinfo.github.io/golemcrypto/reference/compute_t_quantile.md).
The expected shortfall is the average loss beyond it, \$\$\mathrm{ES} =
\frac{1}{1 - \ell} \int\_{-\infty}^{q} L(z) f(z) \\ dz\$\$ where
\\\ell\\ is `level` and \\f\\ the density of the scaled Student-t
distribution.

## Examples

``` r
golemcrypto:::compute_garch_risk(mu = 0, sigma = 2.5, nu = 4, level = 0.95)
#> $var
#> [1] 3.69848
#> 
#> $es
#> [1] 5.47662
#> 
```
