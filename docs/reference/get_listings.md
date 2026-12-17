# Get the latest market listings

Returns the listings of the coins by market cap, with their price,
volume, price changes from 24 hours to 90 days, market cap and dominance
in USD.

## Usage

``` r
get_listings()
```

## Value

list with `data`, a data frame with one row per coin sorted by market
cap, and `time`, when it was downloaded (both `NULL` until a download
works), and `problem`, `NULL` when the last download worked and
otherwise a sentence on why it failed

## Details

The listings are downloaded again when they are older than 10 minutes,
and the download is shared by all sessions and app runs in the same R
process, so the API is called at most once in that time.

The listings need a 'CoinMarketCap' API key in the
`COINMARKETCAP_APIKEY` environment variable, see the README. A failed
download, for example when the key has used up its credits, is tried
again after 10 minutes. Until then the previous listings and their time
are kept, so the time stays truthful, and `problem` tells the visitors
of the app why, see
[`generate_listings_problem()`](https://sedzinfo.github.io/golemcrypto/reference/generate_listings_problem.md).

## Examples

``` r
# without a working key the listings stay empty and `problem` says why
listings <- get_listings()
listings$time
#> [1] "2026-12-17 15:07:23 EET"
head(listings$data)
#>           name_symbol    USD_price USD_volume_24h USD_volume_change_24h USD_percent_change_24h USD_percent_change_7d USD_percent_change_30d USD_percent_change_60d USD_percent_change_90d
#>                <char>        <num>          <num>                 <num>                  <num>                 <num>                  <num>                  <num>                  <num>
#> 1:      Bitcoin (BTC) 4.555251e+04    32150361956              9.045043            3.659035882           -5.69647957          -29.981323669          -44.351428998          -41.602209798
#> 2:     Ethereum (ETH) 1.443807e+03    11855107799             27.285517            5.226072472           -2.29944846          -20.872936628          -40.160782707          -42.186050642
#> 3: Tether USDt (USDT) 9.990244e-01    56041743057              5.891856            0.013933151           -0.05819809            0.005476923            0.029207097           -0.012911873
#> 4:        USDC (USDC) 9.998333e-01    15003516079              9.139612           -0.007402514           -0.01141775            0.015232563           -0.009933256           -0.005222878
#> 5:          BNB (BNB) 4.361576e+02      833307160              4.361200            2.114170390           -2.82862597          -26.566644629          -39.598590489          -41.591948809
#> 6:          XRP (XRP) 7.669116e-01     1332102860              2.987016            4.727378623           -4.53427697          -21.240532670          -40.749617468          -41.987507248
#>    USD_market_cap USD_market_cap_dominance USD_fully_diluted_market_cap    USD_last_updated
#>             <num>                    <num>                        <num>              <POSc>
#> 1:   916513182461                  54.5377                 956602811973 2026-12-17 13:07:33
#> 2:   176594002385                  10.5110                 176594002385                <NA>
#> 3:   171557153503                  10.2084                 180041886641 2026-12-17 13:07:53
#> 4:    69202417134                   4.1171                  69202417134                <NA>
#> 5:    57358361521                   3.4131                  57358361521                <NA>
#> 6:    48888017761                   2.9085                  76691159140                <NA>
```
