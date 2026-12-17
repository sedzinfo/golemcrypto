# Generate the button colors of the light or dark mode

Generates the background colors of plotly buttons for the light or dark
mode.

## Usage

``` r
generate_button_colors(mode)
```

## Arguments

- mode:

  `"light"` or `"dark"`, the mode of the app

## Value

list with the `bgcolor` and `activecolor` of the buttons, as used by a
plotly `rangeselector`

## Details

plotly buttons default to a light background, which hides the light text
of the dark mode.

## Examples

``` r
golemcrypto:::generate_button_colors(mode = "dark")
#> $bgcolor
#> [1] "#343a40"
#> 
#> $activecolor
#> [1] "#6c757d"
#> 
```
