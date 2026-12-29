# Analyze the seasonality of a coin

Asks whether some days of the week, weeks of the year, months or years
of the halving cycle bring better returns than others.

## Usage

``` r
compute_seasonality_analysis(
  history,
  period = c("day", "week", "month", "year", "turn", "santa", "half")
)
```

## Arguments

- history:

  price history of one coin from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  with all of it

- period:

  `"day"`, `"week"`, `"month"` or `"year"`, or a calendar effect:
  `"turn"` (the turn of the month), `"santa"` (the Santa rally) or
  `"half"` (Sell in May)

## Value

`NULL` when the history has no complete period with one before it, or a
list with:

- coin, period:

  What was analyzed.

- returns:

  The returns of
  [`compute_seasonal_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonal_returns.md).

- groups:

  A row per group that has returns, in their natural order: `group`,
  `returns` (how many), `mean_pct`, `median_pct`, `up_pct` (the share of
  the returns above 0), `best_pct` and `worst_pct`.

- all:

  The same numbers for all the returns together, as a list.

- p_value:

  The p-value of the Kruskal-Wallis test, `NA` when fewer than two
  groups have returns, or no group has two.

## Details

The returns of the complete periods (see
[`compute_seasonal_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonal_returns.md))
are summed up by group, and a Kruskal-Wallis test asks whether the
differences between the groups are larger than chance would give. The
test compares the ranks of the returns, so a few extreme months do not
decide it, but it takes the returns as independent, which crypto returns
are only roughly: calm and wild stretches come in runs.

Of the \\n_g\\ returns \\r_i\\ of a group \\g\\, the table has the mean
\\\bar{r}\_g = \frac{1}{n_g} \sum_i r_i\\, the median, the best and the
worst, and the share of the returns above 0, \$\$up\\pct_g =
\frac{100}{n_g} \sum_i 1(r_i \> 0)\$\$ With \\k\\ groups, \\N\\ returns
in all and \\R_g\\ the sum of the ranks of the returns of group \\g\\
among all of them, the Kruskal-Wallis statistic is \$\$H =
\frac{\frac{12}{N (N + 1)} \sum\_{g=1}^{k} \frac{R_g^2}{n_g} - 3 (N +
1)}{1 - \sum_j (t_j^3 - t_j) / (N^3 - N)}\$\$ where \\t_j\\ is the
number of returns tied at the \\j\\-th tied value. The p-value is the
chance that a chi-squared variable with \\k - 1\\ degrees of freedom is
at least \\H\\.

The calendar effects (`"turn"`, `"santa"` and `"half"`, see
[`compute_seasonal_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonal_returns.md))
have two groups, the returns in the effect and the rest, for which the
test is the same as a Wilcoxon rank-sum test.

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
analysis <- compute_seasonality_analysis(history = history, period = "month")
analysis$groups
#>    group returns   mean_pct median_pct    up_pct    best_pct   worst_pct
#> 1    Jan       2  -2.838376  -2.838376   0.00000  -1.9521293  -3.7246221
#> 2    Feb       3   9.785097   8.631190 100.00000  13.4367624   7.2873377
#> 3    Mar       3 -12.080873 -16.353412  33.33333   9.9877262 -29.8769319
#> 4    Apr       3  18.941707  21.077401 100.00000  25.0094315  10.7382902
#> 5    May       3 -17.834478 -17.058443   0.00000 -11.7578238 -24.6871670
#> 6    Jun       3   9.462796  11.342280  66.66667  17.6868862  -0.6407773
#> 7    Jul       3   8.880497  11.046073  66.66667  16.7173152  -1.1218978
#> 8    Aug       3  -6.272234  -3.115910   0.00000  -0.6649381 -15.0358547
#> 9    Sep       3  -5.700876  -5.679658   0.00000  -1.9608314  -9.4621388
#> 10   Oct       3  -8.844692 -22.876971  33.33333  20.6378727 -24.2949772
#> 11   Nov       3   5.944941  13.419058  66.66667  27.1729420 -22.7571752
#> 12   Dec       3  -5.064084  -4.692561  33.33333   1.7316658 -12.2313566
analysis$p_value
#> [1] 0.09097293
generate_seasonality_text(analysis = analysis)
#> $groups
#> $groups$headline
#> [1] "Best month: April, mean +18.9%; worst: May, −17.8%"
#> 
#> $groups$points
#> [1] "April: mean +18.9%, median +21.1%, up 3 of 3 times (100%)."            "May: mean −17.8%, median −17.1%, up 0 of 3 times (0%)."               
#> [3] "All 35 months together: mean −0.4%, median −1.1%, up 43% of the time."
#> 
#> 
#> $chance
#> $chance$headline
#> [1] "The differences between the months could well be chance (p = 0.091)"
#> 
#> $chance$points
#> [1] "A Kruskal-Wallis test asks whether the returns of the months could all come from the same distribution: p = 0.091, so differences as large as these would turn up in about 9% of histories in which they did not matter."
#> [2] "The returns run from 1 Feb 2023 to 31 Dec 2025: 35 months, 2 to 3 per group."                                                                                                                                            
#> [3] "With 12 months to pick from, the best one looks good partly by luck, and a pattern of the past need not hold: the crypto market has changed a lot since 2013."                                                           
#> 
#> 
```
