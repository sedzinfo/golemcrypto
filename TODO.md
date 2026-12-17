# TODO

## Help pages

- **Size of the site**: `docs/` is 94 MB. `reference/plot_timeseries.html` is 18.4 MB, with
  three plotly charts of the full BTC history, and `search.json` is 22 MB, most of it that page.
  Slow on phones. The examples of `plot_timeseries()` now use a short made-up history, so the
  next rebuild of the site makes the page much smaller; check it then. Further ways to shrink
  it: drop plotly's `attrs` (a copy of the data) after `plotly_build()`, round the prices, and
  use `hovertemplate` in place of `text`.
- **British text shared with golemmarkets and golemstockindices**: "has not got back" in
  `drawdown_text()` (R/fct_drawdown.R) and "rise towards it" in `volatility_text()`
  (R/fct_volatility.R). American: "has not gotten back" and "rise toward it". golemmarkets
  compares these strings with golemcrypto's (`dev/equivalence.R`), so change them in all three
  packages at once, and in the tests that quote them (test-fct_drawdown.R, test-fct_volatility.R).
  Also "towards" in `inst/app/about.md:230`, which describes the same sentence.
- **Names without a verb, for you to decide**: they were not on the rename sheet of 2026-12-17.
  A rename also changes the tests, `_pkgdown.yml`, the vignettes and the copies in
  golemstockindices and golemmarkets.
  - tables: `drawdown_table()`, `seasonality_table()`, `listings_table()`;
  - page text: `drawdown_text()`, `seasonality_text()`, `volatility_text()`, `forecast_text()`,
    `updated_text()` and the smaller helpers (`days_text()`, `money_text()`, `price_text()`,
    `p_text()`, `how_often()`, `move_verdict()`, `volume_verdict()`, `volatility_level()`,
    `group_label()`, `group_line()`). AGENTS.md may count them as page pieces named for what
    they return. `csv_download()` returns a download handler;
  - `long_date()` and `short_date()`: `format_long_date()` and `format_short_date()` would match
    `format_number()`.
  Kept on purpose: `fetch_listings()`, `download_history()`, `has_gaps()` and `keep_history()`
  start with a verb that says what they do, and `with_seed()` follows the idiom of withr.
- **Site shows the old names**: `docs/` (pkgdown) still has the old function names until its next
  build, and the build leaves the old reference pages behind. Delete them or not, your call:
  `docs/reference/<old>.html` for bollinger_bands, button_colors, change_color, coin_history,
  coin_label, disk_cache, drawdown, drawdown_analysis, drawdown_csv, drawdown_episodes,
  effect_days, file_stem, garch_fit, garch_forecast, garch_risk, garch_variance, iso_week,
  key_info, kupiec_test, listings_problem, minutes_since, monthly_returns, moving_average,
  normalize_prices, period_bounds, relative_prices, rolling_sum, rsi, seasonal_returns,
  seasonality_analysis, seasonality_csv, shift, t_quantile, tail_probability, text_color,
  use_api_key, volatility_analysis, volatility_csv, volume_ratio.
- **Examples that use the API**: the example of `get_listings()` runs without `try()` and uses one
  credit when `COINMARKETCAP_APIKEY` is set (R CMD check does not see the key). Wrap it in
  `if (interactive())` if you do not want that.
- **Data of CoinMarketCap on the site**: the help pages and articles of `docs/` show its prices and
  listings (for example the Bitcoin history in `plot_timeseries()`); check that its terms allow
  publishing them (AGENTS.md: check we have the license to publish data of others).

## Articles

- **market.Rmd**: the page, the live one too, was built without the API key. It shows the note
  of line 21 and the code, but no listings, treemap or table. The key is only in
  `golemcrypto/.Renviron`, which R reads only when it starts in the package folder, and
  `r_pkgdown_all.ps1` (shell_scripts, line 144) starts Rscript in the folder it is run from.
  Rebuild with the key set, for example in `~/.Renviron`. Until then
  `docs/articles/market_files/` (plotly and DT, from a build of 6 Dec) is unused.
- **golemcrypto.Rmd:72-74**: the page is 5.7 MB. The candlestick chart of
  `plot_timeseries(history = btc)` carries 5.6 MB of JSON: 2.4 MB of plotly's `attrs` and
  2.0 MB of hover text, the causes of the size item above. The drawdowns chart of
  analyses.Rmd:115-117 is 1.7 MB the same way. golemstockindices drops the `attrs` with
  `compact_traces()` (R/utils_helpers.R) and uses `hovertemplate`: its candlestick chart of
  nearly twice the days is 2.0 MB.
- **analyses.Rmd:54, 100**: `volatility_text()$month` and `drawdown_text()$now` are
  printed as lists, so each sentence is one line of up to 220 characters, read only by
  scrolling sideways. golemstockindices prints the headline and wraps the points:
  `writeLines(strwrap(paste("-", text$month$points), width = 70, exdent = 2))`.
- **analyses.Rmd:123, 167**: `drawdown_table()` and `seasonality_table()` are not in a
  `::: {style="overflow-x: auto;"}` block, so on narrow screens their right-hand columns run
  off the page: in a print about 600 px wide the drawdown table stops at "Days to trough" and
  the seasonality table at "Worst". golemstockindices wraps both.
- **golemcrypto.Rmd:73, 122, 128-131**: on phones, the Linear and Log buttons of
  `plot_compare()` cover the start of its title ("rmalized close", "e to Bitcoin (BTC)"),
  and the range buttons of `plot_timeseries()` run under them, so "1 month", "7 days" and
  "all" are cut or hidden.
