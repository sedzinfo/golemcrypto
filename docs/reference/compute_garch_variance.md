# Compute the conditional variance of a GARCH(1,1) model

Computes the variance the model expects for each day, which depends only
on the days before it.

## Usage

``` r
compute_garch_variance(e, omega, alpha, beta, start)
```

## Arguments

- e:

  numeric vector of the returns minus their mean

- omega, alpha, beta:

  parameters of the model

- start:

  variance of the first day

## Value

numeric vector of variances, as long as `e`

## Details

The variance of day \\t\\ is \$\$\sigma_t^2 = \omega + \alpha
e\_{t-1}^2 + \beta \sigma\_{t-1}^2\$\$ where \\e_t\\ is the return of
day \\t\\ minus its mean, and \\\sigma_1^2\\ is `start`.

## Examples

``` r
golemcrypto:::compute_garch_variance(
  e = c(1, -2, 0.5, 3), omega = 0.1, alpha = 0.1, beta = 0.8,
  start = 2
)
#> [1] 2.000 1.800 1.940 1.677
```
