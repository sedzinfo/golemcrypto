# Fit a GARCH(1,1) model with Student-t errors

Fits the model of daily volatility most used in finance by maximum
likelihood with [`stats::optim()`](https://rdrr.io/r/stats/optim.html).

## Usage

``` r
compute_garch_fit(r)
```

## Arguments

- r:

  numeric vector of daily returns, in percent

## Value

list with `mu`, `omega`, `alpha`, `beta`, `nu` and `start`, the variance
of the first day, or `NULL` when the fit fails

## Details

A day's return is \\\mu + \sigma_t z_t\\, where \\z_t\\ follows a
Student-t distribution with \\\nu\\ degrees of freedom, scaled to a
variance of 1, and \\\sigma_t^2\\ follows
[`compute_garch_variance()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_variance.md),
started at the sample variance of the returns. The parameters maximize
the log-likelihood \$\$\ell = \sum_t \left\[ \ln\Gamma\left(\frac{\nu +
1}{2}\right) - \ln\Gamma\left(\frac{\nu}{2}\right) -
\frac{1}{2}\ln\left(\pi (\nu - 2)\right) - \frac{1}{2}\ln\sigma_t^2 -
\frac{\nu + 1}{2} \ln\left(1 + \frac{(r_t - \mu)^2}{\sigma_t^2 (\nu -
2)}\right) \right\]\$\$ in a form that keeps \\\omega\\ positive,
\\\alpha\\ and \\\beta\\ positive with \\\alpha + \beta\\ below 1, and
\\\nu\\ above 2: \\\omega = e^{p_2}\\, \\\alpha + \beta = 0.999 / (1 +
e^{-p_3})\\, \\\alpha = (\alpha + \beta) / (1 + e^{-p_4})\\ and \\\nu =
2.05 + e^{p_5}\\, with \\p_1, \ldots, p_5\\ free.

## Examples

``` r
set.seed(1)
golemcrypto:::compute_garch_fit(
  r = rnorm(1000, sd = 3)
)[c("alpha", "beta", "nu")]
#> $alpha
#> [1] 3.165167e-05
#> 
#> $beta
#> [1] 0.4641205
#> 
#> $nu
#> [1] 4557.462
#> 
```
