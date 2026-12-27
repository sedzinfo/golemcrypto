# Compute the volume of each day against the days before it

Computes each day's volume divided by the median volume of the `days`
days before it: 2 is twice the usual volume of the time, 0.5 half of it.

## Usage

``` r
compute_volume_ratio(volume, days = 30)
```

## Arguments

- volume:

  numeric vector of daily volumes, sorted by date

- days:

  number of days before each day to compare with

## Value

numeric vector as long as `volume`, `NA` where there is no ratio

## Details

The median keeps a single busy day from raising the bar, and the ratio
follows the coin's volume as it grows over the years. Days without
volume (0 or missing, as 'CoinMarketCap' has for the earliest days of
some coins) are left out, and a day needs volume on two thirds of the
days before it: \$\$\mathrm{ratio}\_t =
\frac{v_t}{\mathrm{median}(v\_{t-d}, \ldots, v\_{t-1})}\$\$ where \\d\\
is `days`.

## Examples

``` r
golemcrypto:::compute_volume_ratio(
  volume = c(rep(100, 30), 300, 50),
  days = 30
)
#>  [1]  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA  NA 3.0 0.5
```
