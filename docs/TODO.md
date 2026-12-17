# TODO

## Help pages

- **Size of the site**: the rebuild of 2026-12-17 brought `docs/` from
  94 MB to 39 MB: `reference/plot_timeseries.html` from 18.4 MB to 1.1
  MB, and `search.json` from 22 MB to 2.4 MB. The largest page is now
  `articles/golemcrypto.html`, 5.5 MB. Further ways to shrink it: drop
  plotly’s `attrs` (a copy of the data) after `plotly_build()`, round
  the prices, and use `hovertemplate` in place of `text`.
- **British text shared with golemmarkets and golemstockindices**: “has
  not got back” in
  [`drawdown_text()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_text.md)
  (R/fct_drawdown.R) and “rise towards it” in
  [`volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md)
  (R/fct_volatility.R). American: “has not gotten back” and “rise toward
  it”. golemmarkets compares these strings with golemcrypto’s
  (`dev/equivalence.R`), so change them in all three packages at once,
  and in the tests that quote them (test-fct_drawdown.R,
  test-fct_volatility.R). Also “towards” in `inst/app/about.md:230`,
  which describes the same sentence.
- **Names without a verb, for you to decide**: they were not on the
  rename sheet of 2026-12-17. A rename also changes the tests,
  `_pkgdown.yml`, the vignettes and the copies in golemstockindices and
  golemmarkets.
  - tables:
    [`drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md),
    [`seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_table.md),
    [`listings_table()`](https://sedzinfo.github.io/golemcrypto/reference/listings_table.md);
  - page text:
    [`drawdown_text()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_text.md),
    [`seasonality_text()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_text.md),
    [`volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_text.md),
    [`forecast_text()`](https://sedzinfo.github.io/golemcrypto/reference/forecast_text.md),
    [`updated_text()`](https://sedzinfo.github.io/golemcrypto/reference/updated_text.md)
    and the smaller helpers (`days_text()`, `money_text()`,
    `price_text()`, `p_text()`,
    [`how_often()`](https://sedzinfo.github.io/golemcrypto/reference/how_often.md),
    [`move_verdict()`](https://sedzinfo.github.io/golemcrypto/reference/move_verdict.md),
    [`volume_verdict()`](https://sedzinfo.github.io/golemcrypto/reference/volume_verdict.md),
    [`volatility_level()`](https://sedzinfo.github.io/golemcrypto/reference/volatility_level.md),
    `group_label()`, `group_line()`). AGENTS.md may count them as page
    pieces named for what they return.
    [`csv_download()`](https://sedzinfo.github.io/golemcrypto/reference/csv_download.md)
    returns a download handler;
  - `long_date()` and `short_date()`: `format_long_date()` and
    `format_short_date()` would match `format_number()`. Kept on
    purpose:
    [`fetch_listings()`](https://sedzinfo.github.io/golemcrypto/reference/fetch_listings.md),
    [`download_history()`](https://sedzinfo.github.io/golemcrypto/reference/download_history.md),
    [`has_gaps()`](https://sedzinfo.github.io/golemcrypto/reference/has_gaps.md)
    and
    [`keep_history()`](https://sedzinfo.github.io/golemcrypto/reference/keep_history.md)
    start with a verb that says what they do, and
    [`with_seed()`](https://sedzinfo.github.io/golemcrypto/reference/with_seed.md)
    follows the idiom of withr.
- **Examples that use the API**: the example of
  [`get_listings()`](https://sedzinfo.github.io/golemcrypto/reference/get_listings.md)
  runs without [`try()`](https://rdrr.io/r/base/try.html) and uses one
  credit when `COINMARKETCAP_APIKEY` is set (R CMD check does not see
  the key). Wrap it in `if (interactive())` if you do not want that.
- **Data of CoinMarketCap on the site**: the help pages and articles of
  `docs/` show its prices and listings (for example the Bitcoin history
  in
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md));
  check that its terms allow publishing them (AGENTS.md: check we have
  the license to publish data of others).

## Articles

- **market.Rmd**: the page, the live one too, was built without the API
  key. It shows the note of line 21 and the code, but no listings,
  treemap or table. The key is only in `golemcrypto/.Renviron`, which R
  reads only when it starts in the package folder, and
  `r_pkgdown_all.ps1` (shell_scripts, line 144) starts Rscript in the
  folder it is run from. Rebuild with the key set, for example in
  `~/.Renviron`. Until then `docs/articles/market_files/` (plotly and
  DT, from a build of 6 Dec) is unused.
- **golemcrypto.Rmd:72-74**: the page is 5.7 MB. The candlestick chart
  of `plot_timeseries(history = btc)` carries 5.6 MB of JSON: 2.4 MB of
  plotly’s `attrs` and 2.0 MB of hover text, the causes of the size item
  above. The drawdowns chart of analyses.Rmd:115-117 is 1.7 MB the same
  way. golemstockindices drops the `attrs` with `compact_traces()`
  (R/utils_helpers.R) and uses `hovertemplate`: its candlestick chart of
  nearly twice the days is 2.0 MB.
- **analyses.Rmd:54, 100**: `volatility_text()$month` and
  `drawdown_text()$now` are printed as lists, so each sentence is one
  line of up to 220 characters, read only by scrolling sideways.
  golemstockindices prints the headline and wraps the points:
  `writeLines(strwrap(paste("-", text$month$points), width = 70, exdent = 2))`.
- **analyses.Rmd:123, 167**:
  [`drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)
  and
  [`seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_table.md)
  are not in a `::: {style="overflow-x: auto;"}` block, so on narrow
  screens their right-hand columns run off the page: in a print about
  600 px wide the drawdown table stops at “Days to trough” and the
  seasonality table at “Worst”. golemstockindices wraps both.
- **golemcrypto.Rmd:73, 122, 128-131**: on phones, the Linear and Log
  buttons of
  [`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
  cover the start of its title (“rmalized close”, “e to Bitcoin (BTC)”),
  and the range buttons of
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
  run under them, so “1 month”, “7 days” and “all” are cut or hidden.
