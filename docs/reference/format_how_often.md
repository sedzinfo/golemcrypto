# Describe how often something happens

Describes in words how many times a year something happens.

## Usage

``` r
format_how_often(per_year)
```

## Arguments

- per_year:

  times a year

## Value

character string such as "about 3 times a year" or "about once every 4
years"

## Examples

``` r
golemcrypto:::format_how_often(per_year = c(0, 0.25, 3))
#> [1] "never before in its history" "about once every 4.0 years"  "about 3.0 times a year"     
```
