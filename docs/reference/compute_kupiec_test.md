# Test a value at risk with Kupiec's test

Tests whether the value at risk is exceeded as often as it should be,
with the likelihood ratio test of Kupiec (1995).

## Usage

``` r
compute_kupiec_test(exceedances, days, p)
```

## Arguments

- exceedances:

  number of days with a loss beyond the value at risk

- days:

  number of days tested

- p:

  share of days it should be exceeded on, such as 0.05

## Value

p-value of the test

## Details

The test compares the share of days with a loss beyond the value at
risk, \\\hat{p} = x / n\\, with the share it promises, \\p\\, such as
5%. With \\x\\ exceedances in \\n\\ days and \\\ln L(q) = (n - x)
\ln(1 - q) + x \ln q\\, the statistic is \$\$LR = 2 \left\[ \ln
L(\hat{p}) - \ln L(p) \right\]\$\$ which follows a chi-squared
distribution with 1 degree of freedom when the value at risk is right.
The result is its upper tail probability.

## Examples

``` r
golemcrypto:::compute_kupiec_test(
  exceedances = c(18, 40),
  days = 365,
  p = 0.05
)
#> [1] 9.520191e-01 5.453917e-06
```
