# TODO

## Help pages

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
- **docs/TODO.html**: this file is a page of the live site, listed in
  docs/sitemap.xml. pkgdown renders every Markdown file at the root
  except README, LICENSE and NEWS, whatever `.Rbuildignore` says, so
  each build makes it again. golemstockindices has the same item.

## After the chart changes of 2026-12-27

- **Screenshots of the README** (man/figures/crypto1.png, crypto9.png
  and crypto3.png): they show the old places of the buttons and the long
  range labels. Take them again.
- **manifest.json** was made before the changes: make it again before
  the next deploy.
- **golemmarkets**: its copies of `range_buttons`,
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md),
  [`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md),
  [`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md),
  [`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
  and
  [`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
  now differ from the ones here, and `dev/equivalence.R` reports it. Its
  TODO.md lists the changes to make there.
