# TODO

## Help pages

- **Rebuild** the site (`docs/`), `golemcrypto.pdf` and the tarball with `generate_package.R`, and
  `manifest.json` with `r_manifest_update_all`: they still show the garch functions,
  `compute_kupiec_test()` and `compute_volume_ratio()` as internal.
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

## Charts

A change to a chart also goes into its copies in golemstockindices and golemmarkets.

- **Titles under plotly's toolbar, in the app**: phones and tablets always show the toolbar, and it
  covers the titles of `plot_returns_calendar()`, `plot_seasonality()`, `plot_volatility()` and
  `plot_drawdowns()`; only `plot_timeseries()` and `plot_compare()` keep a row free for it. Every
  pkgdown site moves it above the chart on touch screens (`sedzinfo.github.io/pkgdown/sites.css`).
  One rule for every app in `sedzinfo.github.io/shiny/apps.css`? golemstockindices' TODO.md asks
  the same.
- **Icons of plotly's toolbar in the articles**: pkgdown's rule `.icon {float: right}`, made for its
  own icons, catches these too: each group stands in reverse order, with no gaps. This line in
  `sedzinfo.github.io/pkgdown/sites.css` puts them right on every site:
  `.js-plotly-plot .modebar-btn .icon {float: none;}`
- **Long names in `plot_timeseries()`**: on a phone of 360 px the name of a coin has 208 px beside
  the Linear and Log buttons, and runs under them when it is longer: 1,258 of the 7,619 coins,
  none of them in the top 100. Cut those names, or leave them?
- **Volume axis of `plot_timeseries()` in the app, on phones**: its labels (300B, 200B, 100B, 0) run
  into each other, as the panel is only 28 px high. `nticks = 3` leaves two of them, but on a
  laptop too, where all four fit.
- **`plot_compare()`** with 9 or 10 coins, which the app allows, warns "n too large, allowed
  maximum for palette Set2 is 8". The colors are fine.
- **pkgdown/assets/card.png**, the picture that links to the site show: it has the app of before
  the Bollinger bands and the RSI (November 2026), with the old places of the buttons.
  `dev/card.R` of rexplainerdashboard draws such a card.
