# Stop when a price history holds more than one coin

Stops with a clear error when a price history holds several coins, for
the functions that work on one coin at a time, instead of giving a wrong
result.

## Usage

``` r
check_one_coin(history)
```

## Arguments

- history:

  price history from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)

## Value

`history`, invisibly, when it holds at most one coin

## Examples

``` r
history <- data.frame(name_symbol = c("Alpha (A)", "Beta (B)"))
try(golemcrypto:::check_one_coin(history = history))
#> Error : history holds 2 coins, keep one of them first, for example history[history$name_symbol == "Alpha (A)", ]
```
