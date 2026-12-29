# TODO

## Help pages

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
- **docs/TODO.html**: this file is a page of the live site, listed in
  docs/sitemap.xml. pkgdown renders every Markdown file at the root
  except README, LICENSE and NEWS, whatever `.Rbuildignore` says, so
  each build makes it again. `redirects:` in `_pkgdown.yml`, as in
  golemstockindices, makes the page a link to the home page and keeps it
  out of the sitemap and the search; delete `docs/TODO.md` once.

## Charts

A change to a chart also goes into its copies in golemstockindices and
golemmarkets.

- **Titles under plotly’s toolbar, in the app**: phones and tablets
  always show the toolbar, and it covers the titles of
  [`plot_returns_calendar()`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md),
  [`plot_seasonality()`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md),
  [`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
  and
  [`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md);
  only
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
  and
  [`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
  keep a row free for it. Every pkgdown site moves it above the chart on
  touch screens (`sedzinfo.github.io/pkgdown/sites.css`). One rule for
  every app in `sedzinfo.github.io/shiny/apps.css`? golemstockindices’
  TODO.md asks the same.
- **Icons of plotly’s toolbar in the articles**: pkgdown’s rule
  `.icon {float: right}`, made for its own icons, catches these too:
  each group stands in reverse order, with no gaps. This line in
  `sedzinfo.github.io/pkgdown/sites.css` puts them right on every site:
  `.js-plotly-plot .modebar-btn .icon {float: none;}`
- **Long names in
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)**:
  on a phone of 360 px the name of a coin has 208 px beside the Linear
  and Log buttons, and runs under them when it is longer: 1,258 of the
  7,619 coins, none of them in the top 100. Cut those names, or leave
  them?
- **Volume axis of
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
  in the app, on phones**: its labels (300B, 200B, 100B, 0) run into
  each other, as the panel is only 28 px high. `nticks = 3` leaves two
  of them, but on a laptop too, where all four fit.
- **[`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)**
  with 9 or 10 coins, which the app allows, warns “n too large, allowed
  maximum for palette Set2 is 8”. The colors are fine.
- **pkgdown/assets/card.png**, the picture that links to the site show:
  it has the app of before the Bollinger bands and the RSI (November
  2026), with the old places of the buttons. `dev/card.R` of
  rexplainerdashboard draws such a card.
