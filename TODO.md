# TODO

## Live app

- On 2026-12-30 Connect Cloud shows "Content Unavailable" (error 402) in place of all five apps
  there, probably because the usage credits of the month are used up ([limits](https://docs.posit.co/connect-cloud/user/usage.html)).
  When the app runs again, check that its chart titles are in the middle; if not, publish it again.

## Help pages

- **Rebuild** the site (`docs/`) with `r_prepare_all golemcrypto -Only install,pkgdown`: its charts
  are from before the titles went to the middle.
- **Pages of old function names** in `docs/reference/`, such as `volatility_text.html`, which a build
  leaves there (19, each as `.html` and `.md`): delete those that have no page in `man/` any more.
  `compute_rolling_sd.html` is a redirect that each build makes: it stays.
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

- **Long titles on phones**: the titles of `plot_drawdowns()` and `plot_seasonality()` lose 10 to
  26 px at each end for World Liberty Financial USD (USD1) and Artificial Superintelligence Alliance
  (FET). The other 48 of 50 large coins fit from 360 px on. Break such a title after the name of the
  coin, or leave it?
- **Phones narrower than 352 px**, such as the outer screen of a folding phone: in
  `plot_volatility()`, `plot_drawdowns()` and `plot_seasonality()` the last button of plotly's
  toolbar goes to a second row, where a long title runs under it. Without the box and lasso tools,
  which `plot_timeseries()` already leaves out, the toolbar fits one row.
- **Icons of plotly's toolbar in the articles**: pkgdown's rule `.icon {float: right}`, made for its
  own icons, catches these too: each group stands in reverse order, with no gaps. This line in
  `sedzinfo.github.io/pkgdown/sites.css` puts them right on every site:
  `.js-plotly-plot .modebar-btn .icon {float: none;}`
- **Volume axis of `plot_timeseries()` in the app, on phones**: its labels (300B, 200B, 100B, 0) run
  into each other, as the panel is only 28 px high. `nticks = 3` leaves two of them, but on a
  laptop too, where all four fit.
- **`plot_compare()`** with 9 or 10 coins, which the app allows, warns "n too large, allowed
  maximum for palette Set2 is 8". The colors are fine.
- **Pictures of the README** (`man/figures/`: crypto1, 3, 6, 7, 8 and 9): the chart titles are still
  at the left. Take them again.
- **pkgdown/assets/card.png**, the picture that links to the site show: it has the app of before
  the Bollinger bands and the RSI (November 2026), with the old places of the buttons.
  `dev/card.R` of rexplainerdashboard draws such a card.
