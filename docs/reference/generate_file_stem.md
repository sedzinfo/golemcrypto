# Generate a file name stem from a label

Generates a file name stem from a label: lower case, with every run of
characters other than letters and digits replaced by a hyphen, so that
"Bitcoin (BTC)" becomes "bitcoin-btc".

## Usage

``` r
generate_file_stem(label)
```

## Arguments

- label:

  character string, such as a coin label

## Value

character string that can be used in a file name

## Examples

``` r
golemcrypto:::generate_file_stem(label = "Bitcoin (BTC)")
#> [1] "bitcoin-btc"
```
