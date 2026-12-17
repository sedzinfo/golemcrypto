# Download the latest market listings

Calls the 'CoinMarketCap' API with the key from
[`set_api_key()`](https://sedzinfo.github.io/golemcrypto/reference/set_api_key.md).

## Usage

``` r
fetch_listings()
```

## Value

data frame with one row per coin, sorted by market cap, with a
`name_symbol` label and the USD price, volume, price change, market cap
and dominance columns shown in the app

## Examples

``` r
# needs an API key and an internet connection
listings <- try(golemcrypto:::fetch_listings())
if (!inherits(listings, "try-error")) head(listings)
#>           name_symbol    USD_price USD_volume_24h USD_volume_change_24h USD_percent_change_24h USD_percent_change_7d USD_percent_change_30d USD_percent_change_60d USD_percent_change_90d
#>                <char>        <num>          <num>                 <num>                  <num>                 <num>                  <num>                  <num>                  <num>
#> 1:      Bitcoin (BTC) 4.555814e+04    32150361956              9.045043            3.671839700         -5.6848313350          -29.972675061          -44.344555365          -41.594996585
#> 2:     Ethereum (ETH) 1.444014e+03    11855107799             27.285517            5.241167457         -2.2854330303          -20.861585621          -40.152198598          -42.177757063
#> 3: Tether USDt (USDT) 9.988733e-01    56040450392              5.889413           -0.001194804         -0.0733151356           -0.009649753            0.014076831           -0.028035768
#> 4:        USDC (USDC) 9.999413e-01    15003516104              9.139612            0.003403453         -0.0006122122            0.026040976            0.000872437            0.005583324
#> 5:          BNB (BNB) 4.361600e+02      833307160              4.361200            2.114737415         -2.8280863930          -26.566236864          -39.598255089          -41.591624478
#> 6:          XRP (XRP) 7.669313e-01     1332102860              2.987016            4.730066940         -4.5318263924          -21.238510940          -40.748096530          -41.986018087
#>    USD_market_cap USD_market_cap_dominance USD_fully_diluted_market_cap    USD_last_updated
#>             <num>                    <num>                        <num>              <POSc>
#> 1:   916626388875                  54.5444                 956720970201 2026-12-17 13:07:34
#> 2:   176619335307                  10.5125                 176619335307                <NA>
#> 3:   171531204029                  10.2069                 180014653779                <NA>
#> 4:    69209895678                   4.1175                  69209895678                <NA>
#> 5:    57358680024                   3.4131                  57358680024                <NA>
#> 6:    48889272700                   2.9086                  76693127776                <NA>
```
