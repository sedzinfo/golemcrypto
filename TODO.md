# TODO

## Help pages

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
- **Examples that use the API**: the example of `get_listings()` runs without `try()` and uses one
  credit when `COINMARKETCAP_APIKEY` is set (R CMD check does not see the key). Wrap it in
  `if (interactive())` if you do not want that.
- **Data of CoinMarketCap on the site**: the help pages and articles of `docs/` show its prices and
  listings (for example the Bitcoin history in `plot_timeseries()`); check that its terms allow
  publishing them (AGENTS.md: check we have the license to publish data of others).
- **docs/TODO.html**: this file is a page of the live site, listed in docs/sitemap.xml. pkgdown
  renders every Markdown file at the root except README, LICENSE and NEWS, whatever
  `.Rbuildignore` says, so each build makes it again. `redirects:` in `_pkgdown.yml`, as in
  golemstockindices, makes the page a link to the home page and keeps it out of the sitemap and
  the search; delete `docs/TODO.md` once.

## After the chart changes of 2026-12-27

- **Linear and Log of `plot_timeseries()`** (seen in docs/articles/golemcrypto.html): the first
  click on one of them moves both down, on a phone onto the range buttons, on a laptop into the
  chart. golemstockindices has the legend under the chart and a fixed top margin, and there they
  stay in place.
- **plotly's toolbar in the articles**: phones always show it, as a half-black box over the first
  lines of the legend. In golemstockindices, `plot_timeseries()` and `plot_compare()` keep a row
  free for it, and the background of `plot_theme()` is a transparent white, not a transparent
  black, from which plotly takes the color of the box.
- **inst/app/about.md:55** still calls the button *7d* by its old name, *7 days*.
- **Screenshots of the README** (man/figures/crypto1.png, crypto9.png and crypto3.png): they show
  the old places of the buttons and the long range labels. Take them again.
- **manifest.json** was made before the changes: make it again before the next deploy.
- **golemmarkets**: its copies of `range_buttons`, `plot_timeseries()`, `plot_compare()`,
  `plot_drawdowns()`, `plot_volatility()` and `plot_forecast()` now differ from the ones here, and
  `dev/equivalence.R` reports it. Its TODO.md lists the changes to make there.
