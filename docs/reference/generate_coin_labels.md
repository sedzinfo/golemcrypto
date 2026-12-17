# Generate labels of coins as "Name (SYMBOL)"

Generates labels of coins with their name and symbol, as they are
identified throughout the package.

## Usage

``` r
generate_coin_labels(coins)
```

## Arguments

- coins:

  data frame with `name` and `symbol` columns

## Value

character vector with one label per row of `coins`

## Details

The label is used in the arguments of
[`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
and in the pickers, tables and plots of the app.

## Examples

``` r
golemcrypto:::generate_coin_labels(coins = data.frame(
  name = c("Bitcoin", "Ethereum"),
  symbol = c("BTC", "ETH")
))
#> [1] "Bitcoin (BTC)"  "Ethereum (ETH)"
```
