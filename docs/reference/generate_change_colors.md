# Generate the colors of price changes

Generates the colors of price changes: losses are red and gains green,
more opaque the larger the change, so that changes near zero take the
color of the page in light and dark mode.

## Usage

``` r
generate_change_colors(strength, gain)
```

## Arguments

- strength:

  numbers from 0, no change, to 1, the largest change

- gain:

  `TRUE` for gains, `FALSE` for losses

## Value

CSS `rgba()` colors, one per `strength`

## Details

The colors are at most 75% opaque, so the text on top stays readable in
both modes.

## Examples

``` r
golemcrypto:::generate_change_colors(strength = c(0, 0.5, 1), gain = TRUE)
#> [1] "rgba(25,135,84,0.000)" "rgba(25,135,84,0.375)" "rgba(25,135,84,0.750)"
```
