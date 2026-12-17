# Generate the text color of the light or dark mode

Generates the body text color of Bootstrap in the light or dark mode.

## Usage

``` r
generate_text_color(mode)
```

## Arguments

- mode:

  `"light"` or `"dark"`, the mode of the app

## Value

CSS color, the body text color of Bootstrap in that mode

## Examples

``` r
golemcrypto:::generate_text_color(mode = "dark")
#> [1] "#dee2e6"
```
