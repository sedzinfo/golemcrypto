# Describe how rare a volume is

Describes a volume in words, by how often a volume that far from usual
comes.

## Usage

``` r
generate_volume_verdict(one_in_days)
```

## Arguments

- one_in_days:

  a volume this far from usual comes about once in so many days

## Value

"normal", "unusual", "rare" or "very rare", with the thresholds of
[`generate_move_verdict()`](https://sedzinfo.github.io/golemcrypto/reference/generate_move_verdict.md),
or `NA`

## Examples

``` r
golemcrypto:::generate_volume_verdict(one_in_days = c(10, 100, 1000, 5000))
#> [1] "normal"    "unusual"   "rare"      "very rare"
```
