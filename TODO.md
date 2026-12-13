# TODO

## Help pages

- **Size of the site**: `docs/` is 94 MB. `reference/plot_timeseries.html` is 18.4 MB, with
  three plotly charts of the full BTC history from the examples of `plot_timeseries()`, and
  `search.json` is 22 MB, most of it that page. Slow on phones. Ways to shrink it: run the
  examples on a shorter period, drop plotly's `attrs` (a copy of the data) after
  `plotly_build()`, round the prices, and use `hovertemplate` in place of `text`.
- 31 of the 98 help pages have their examples in `\dontrun{}`.
