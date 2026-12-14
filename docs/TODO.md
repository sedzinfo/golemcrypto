# TODO

## Help pages

- **Size of the site**: `docs/` is 94 MB.
  `reference/plot_timeseries.html` is 18.4 MB, with three plotly charts
  of the full BTC history from the examples of
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md),
  and `search.json` is 22 MB, most of it that page. Slow on phones. Ways
  to shrink it: run the examples on a shorter period, drop plotly’s
  `attrs` (a copy of the data) after `plotly_build()`, round the prices,
  and use `hovertemplate` in place of `text`.

- 31 of the 98 help pages have their examples in `\dontrun{}`.

- British spellings in text users see: “labelled” in the
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)
  message (R/fct_data.R:444), and “has not got back” in
  [`drawdown_text()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_text.md)
  (R/fct_drawdown.R:268) and in the help of
  [`drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)
  (R/fct_plots.R:665). American: “labeled” and “has not gotten back”.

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
  above. The drawdowns chart of analyses.Rmd:102-104 is 1.7 MB the same
  way. golemstockindices drops the `attrs` with `compact_traces()`
  (R/utils_helpers.R) and uses `hovertemplate`: its candlestick chart of
  nearly twice the days is 2.0 MB.
- **analyses.Rmd:43-44, 89-90**: `volatility_text()$month` and
  `drawdown_text()$now` are printed as lists, so each sentence is one
  line of up to 220 characters, read only by scrolling sideways.
  golemstockindices prints the headline and wraps the points:
  `writeLines(strwrap(paste("-", text$month$points), width = 70, exdent = 2))`.
- **analyses.Rmd:108-110, 148-150**:
  [`drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/drawdown_table.md)
  and
  [`seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/seasonality_table.md)
  are not in a `::: {style="overflow-x: auto;"}` block, so on narrow
  screens their right-hand columns run off the page: in a print about
  600 px wide the drawdown table stops at “Days to trough” and the
  seasonality table at “Worst”. golemstockindices wraps both.
- **analyses.Rmd:93**: “has not got back to its high” is British.
  American: “has not gotten back to its high”, or “has not recovered
  yet”.
- **golemcrypto.Rmd:73, 110, 116-119**: on phones, the Linear and Log
  buttons of
  [`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
  cover the start of its title (“rmalized close”, “e to Bitcoin (BTC)”),
  and the range buttons of
  [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
  run under them, so “1 month”, “7 days” and “all” are cut or hidden.
