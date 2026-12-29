# Analyze the drawdowns of a coin

Computes how far a coin is below its all-time high, and how that
compares with its earlier falls, found as in
[`compute_drawdown_episodes()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_episodes.md).

## Usage

``` r
compute_drawdown_analysis(history, min_depth = 20)
```

## Arguments

- history:

  price history of one coin from
  [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md),
  with all of it: the highs are those of the history given

- min_depth:

  smallest fall of the history to list, in percent below the high

## Value

`NULL` when there are fewer than 2 prices, or a list with:

- coin, first_date, last_date, min_depth:

  What was analyzed.

- now:

  `date` and `close` of the last day, `drawdown_pct`, `high_date` and
  `high_price` of the all-time high, `days_since_high`, and
  `rise_needed_pct` to get back to it. While the price is below the high
  also `low_date` and `low_price`, the lowest close since the high,
  `deepest_pct` how far that is below it, `rank` of the current fall
  among all the falls of the history by that depth, 1 for the deepest,
  and `earlier`, the earlier falls at least as deep, as rows of
  [`compute_drawdown_episodes()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_episodes.md).
  At the high, `previous` holds the last fall of at least `min_depth`
  percent, or no rows.

- episodes:

  The falls of at least `min_depth` percent from
  [`compute_drawdown_episodes()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_episodes.md),
  with their `rank` in front, 1 for the deepest.

- series:

  A row per day: `date`, `close`, `high` (the all-time high so far) and
  `drawdown_pct` (see
  [`compute_drawdown()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown.md)).

- share_under:

  Percent of the days that closed at least `min_depth` percent below the
  high.

- new_highs:

  Days that closed at a new all-time high, the first day of the history
  left out.

## Details

**Now**: the last close against the all-time high, the lowest close
since that high, the rise the price needs to get back to it, and the
earlier falls that went at least as deep as the current one has so far:
how many days they took to get back to their high.

**The history**: the falls of at least `min_depth` percent, the deepest
first, the share of days that closed that far below the high, and the
days that closed at a new all-time high.

With the close \\P_t\\ of day \\t\\ and the highest close up to that day
\\H_t = \max\_{s \le t} P_s\\, the drawdown of the day, in percent, is
\$\$D_t = \left(\frac{P_t}{H_t} - 1\right) \times 100\$\$ Of the last
day \\n\\, the rise needed to get back to the high is
\$\$\left(\frac{H_n}{P_n} - 1\right) \times 100\$\$ With \\m\\ the
`min_depth`, the share of the days that closed at least \\m\\ percent
below the high is \$\$share\\under = \frac{100}{n} \sum\_{t=1}^{n} 1(D_t
\le -m)\$\$ where \\1(\cdot)\\ is 1 when its condition holds and 0
otherwise, and the number of new highs is \\\sum\_{t=2}^{n} 1(P_t \>
H\_{t-1})\\.

## Examples

``` r
# a coin of 3 years, with random daily returns
set.seed(1)
history <- data.frame(
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2023-01-01") + 0:1095,
  close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
)
analysis <- compute_drawdown_analysis(history = history)
analysis$now$drawdown_pct
#> [1] -65.12952
analysis$episodes
#>   rank  peak_date peak_price trough_date trough_price depth_pct days_to_trough recovery_date days_to_recover days_total ongoing
#> 1    1 2023-12-22   182.5464  2025-10-15     55.40858 -69.64686            663          <NA>              NA        740    TRUE
#> 2    2 2023-04-23   155.4188  2023-06-08     96.69682 -37.78306             46    2023-11-03             148        194   FALSE
generate_drawdown_text(analysis = analysis)
#> $now
#> $now$headline
#> [1] "Now: −65.1% from the all-time high, in its deepest fall ever"
#> 
#> $now$points
#> [1] "The all-time high: $182.55 on 22 Dec 2023, 740 days ago. The lowest close since: $55.41 on 15 Oct 2025, −69.6%."
#> [2] "Back to the high takes a rise of +186.8% from the last close of $63.65."                                        
#> [3] "No earlier fall went as deep as −69.6%."                                                                        
#> 
#> 
#> $history
#> $history$headline
#> [1] "Since 1 Jan 2023: 2 falls of 20% or more"
#> 
#> $history$points
#> [1] "The deepest: −69.6%, from $182.55 on 22 Dec 2023 to $55.41 on 15 Oct 2025; it has not gotten back to the high yet."
#> [2] "Of its 1,096 days, 68% closed 20% or more below the high so far, and 31 days set a new all-time high."             
#> 
#> 
```
