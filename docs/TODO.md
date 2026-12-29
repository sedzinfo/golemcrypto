# TODO

## Help pages

- **Rebuild** the site (`docs/`), `golemcrypto.pdf` and the tarball with
  `generate_package.R`, and `manifest.json` with
  `r_manifest_update_all`: they still show the garch functions,
  [`compute_kupiec_test()`](https://sedzinfo.github.io/golemcrypto/reference/compute_kupiec_test.md)
  and
  [`compute_volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volume_ratio.md)
  as internal, and the old names of the functions that now start with a
  verb, such as `volatility_text()`. The build leaves the pages of the
  old names in `docs/reference/` (19, each as `.html` and `.md`): delete
  those that have no page in `man/` any more.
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
