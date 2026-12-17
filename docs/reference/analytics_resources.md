# Add Google Analytics for the public deployment

Loads the cookie banner shared with the sites of sedzinfo.github.io,
which loads Google Analytics only after the visitor accepts, and the
script shared by the apps that reports the tabs and the CSV downloads of
the app as pages and downloads.

## Usage

``` r
analytics_resources()
```

## Value

`tagList` for the head of the page

## Details

The banner has the navy of those sites; the script is
`https://sedzinfo.github.io/shiny/analytics.js`.

## Examples

``` r
golemcrypto:::analytics_resources()
#> <script src="https://sedzinfo.github.io/consent.js" defer></script>
#> <script src="https://sedzinfo.github.io/shiny/analytics.js"></script>
```
