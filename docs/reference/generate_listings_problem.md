# Generate the reason why the market listings cannot be downloaded

Generates the text that tells the visitors of the app when the API key
has used up its credits for the month or the day, and when the limit
resets.

## Usage

``` r
generate_listings_problem(info = get_key_info())
```

## Arguments

- info:

  answer of
  [`get_key_info()`](https://sedzinfo.github.io/golemcrypto/reference/get_key_info.md)

## Value

character string for the visitors of the app

## Details

For any other failure, it says that the download is tried again in 10
minutes.

## Examples

``` r
info <- list(
  status = list(error_code = 0),
  data = list(
    plan = list(
      credit_limit_monthly_reset_timestamp = "2026-11-01T00:00:00.000Z"
    ),
    usage = list(current_month = list(credits_left = 0))
  )
)
golemcrypto:::generate_listings_problem(info = info)
#> [1] "The app has reached its monthly limit of CoinMarketCap requests, so the market data cannot be downloaded until the limit resets on 1 November 2026 at 00:00 UTC. Please come back then."
```
