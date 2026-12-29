Crypto Time Series Analyzer shows the prices of cryptocurrencies from <a href="https://coinmarketcap.com" target="_blank" rel="noopener">CoinMarketCap</a>, in US dollars. This page explains what each tab shows and how its numbers are calculated. The CSV button of each tab downloads the data behind it, unrounded. The app is for exploring market data; it is not investment advice.

**On this page:** [Timeseries](#about-timeseries) · [Compare](#about-compare) · [Linear and log scales](#about-scales) · [Top 100](#about-top100) · [Treemap](#about-treemap) · [Returns calendar](#about-calendar) · [Seasonality](#about-seasonality) · [Volatility](#about-volatility) · [Drawdowns](#about-drawdowns) · [Data and updates](#about-data)

<h3 id="about-timeseries">Timeseries</h3>

The daily prices of one coin, from its first day in CoinMarketCap's data (29 April 2013 at the earliest) to the last day that has ended. Type part of a name or symbol in the search box to find a coin.

**Candles.** One per day, a UTC day from 00:00 to 23:59:59. The body spans the open and the close, and the thin lines reach the day's high and low. A green candle closed above its open, a red one below it. Hover over a day for its four prices.

**close** (the orange line) is the last price of each day. Every calculation in the app starts from it.

**50-day and 200-day average** are simple moving averages of the close:

```
average(t) = (close(t) + close(t−1) + … + close(t−n+1)) / n        n = 50 or 200
```

Each day's value is the mean of the last n closes, that day included, so the first n − 1 days have none, and a coin younger than n days has no line. The averages smooth out the daily swings: a price above its average trades above its recent trend. Traders call the 50-day average crossing above the 200-day one a *golden cross*, and crossing below it a *death cross*. Both lag the price by design, the 200-day average more. Crypto trades every day, so 200 days are about six and a half months, not the ten months that 200 trading days make for shares.

**Volume** is the US dollars of the coin traded that day, on the exchanges CoinMarketCap tracks. Spikes mark unusually busy days. CoinMarketCap has no volume for the earliest days, which show 0; for Bitcoin, until 26 December 2013.

**From high**, the drawdown, is how far each close is below the highest close up to that day:

```
from high(t) = (close(t) / highest close up to t − 1) × 100
```

It is 0% on a day that closes at a new high, and −50% at half of it. The high is taken over the whole history, so zooming in does not change it. A fall needs a larger rise to recover: from −50% the price has to double (+100%), from −80% rise fivefold (+400%), from −90% tenfold (+900%):

```
rise needed = (100 / (100 + from high) − 1) × 100
```

**Indicators.** Two boxes above the chart add two common tools of chart readers. Like the averages, they describe the past and do not predict.

*Bollinger bands*, John Bollinger's, are a gray band around the 20-day average (the dotted line), two standard deviations of the last 20 closes above and below it:

```
middle(t) = average of the last 20 closes
upper(t) = middle(t) + 2 × sd(last 20 closes)        lower(t) = middle(t) − 2 × sd(last 20 closes)
```

The standard deviation divides by 20, not 19, as Bollinger defined it. The band widens when the coin swings and narrows when it is calm; a long narrow stretch, the *squeeze*, often comes before a larger move, in either direction. A close outside the band is far from its recent level: with normally distributed closes about 1 in 20 would be, but prices follow trends, so in a strong rise the coin can ride along the upper band for weeks. Crypto trades every day, so 20 days are under three weeks, not the four weeks that 20 trading days make for shares.

*RSI*, J. Welles Wilder's relative strength index of 1978, is a panel under the prices, from 0 to 100, of the 14-day balance of rises and falls:

```
RSI(t) = 100 − 100 / (1 + average rise(t) / average fall(t))
average rise(t) = (13 × average rise(t−1) + rise(t)) / 14
```

A day's rise is its gain from the close before, or 0 on a fall, and its fall the loss, or 0 on a rise. The first averages are the means of the first 14 days; after that each day counts for 1/14, as Wilder smoothed them. The RSI is 100 when the coin only rose, 0 when it only fell, and 50 when the rises and falls balance. Traders read above 70, the upper dashed line, as *overbought*, a run up that may pause, and below 30 as *oversold*; in a strong trend it can stay beyond either for long. Its axis always runs from 0 to 100.

**Zoom** with the buttons above the chart, from *7d* (7 days) to *all*, or the slider under it; the averages and the drawdown always use the whole history. The buttons count back from the right edge of the chart as it is, so after dragging the slider, *7d* shows the week before the new edge, and *all* brings back the whole history. Each vertical axis follows the days in view, from their lowest to their highest value, so the candles of a week fill the chart and their lows and highs can be compared; the volume and the drawdown keep 0 in view, and the RSI its axis from 0 to 100. Click a legend entry to hide or show its line.

**Linear and Log** switch the axis of the prices (see [Linear and log scales](#about-scales)). Over the whole history the log axis is the fairer view: on the linear one Bitcoin's first four years, all below $1,200, lie flat next to today's tens of thousands, while on the log axis a 10% move is equally tall in any year.

<h3 id="about-compare">Compare</h3>

Up to 10 coins on one chart, each starting at 100, so that coins with very different prices can be compared:

```
index(t) = 100 × close(t) / close(t₀)
```

t₀ is the first day, on or after the start date, on which every selected coin has a price; a coin that started trading after the start date moves t₀ to its first day. The chart title shows t₀.

The index has no unit: it is the price as a percentage of the price on t₀. Read it as what 100 dollars put into the coin at the close of t₀ would be worth, before fees: 150 means +50% since t₀, 80 means −20%, and 1,000 means ten times as much. The ratio of two lines compares two coins: when A is at 300 and B at 150, A has done twice as well as B since t₀.

**Relative to.** Pick one of the selected coins as the base, and the chart shows the others relative to it, their relative strength: the ratio of the two lines, so 100 on t₀ again:

```
relative(t) = 100 × index(t) / index of the base(t)
```

A line that rises did better than the base over that stretch, one that falls did worse, and 120 means 20% better since t₀. Ethereum relative to Bitcoin is the ETH/BTC ratio, which traders watch to see whether the rest of the market leads Bitcoin or lags it, scaled to 100 on t₀. The dashed line at 100 is where a coin did as well as the base. On a day the base has no price, its last close before stands in. The CSV file then holds the base and the relative line of each coin next to its normalized close.

The average growth per year (the compound annual growth rate) after d days is

```
growth per year = ((index(t) / 100) ^ (365 / d) − 1) × 100
```

For example, an index of 400 after two years (730 days) is +100% a year, as 4 ^ (365 / 730) = 2: the money doubled twice. Crypto trades every day, hence 365 days in a year rather than the about 252 trading days of shares.

<h3 id="about-scales">Linear and log scales</h3>

The Linear and Log buttons above the Compare chart change how the vertical axis is drawn, not the data.

- **Linear**: equal distances on the axis are equal differences. 100 → 200 is as tall as 1,000 → 1,100, a rise of 100 points either way, although the first doubled the money and the second added 10%.
- **Log** (logarithmic): equal distances are equal ratios, because each value sits at the height of its logarithm, log₁₀(index). 100 → 200 is as tall as 1,000 → 2,000, as both doubled, and 100 → 1,000 as tall as 1,000 → 10,000. Between powers of ten, plotly may label the gridlines with their first digit only: 2 and 5 after 100 stand for 200 and 500.

<!-- scales example -->

The same two made-up coins on both axes: one doubles every year, the other grows by 25% a year. On the linear axis the slower one looks flat, and the faster one seems to take off only at the end, although both grow at a steady rate. On the log axis both are straight lines, and the steeper line is the faster growth.

A log axis helps when:

- **the moves are large**: over long periods, or for coins that rose tenfold next to coins that rose by half. On a linear axis the largest line squeezes the others into a flat band at the bottom.
- **percentages matter more than points**: a 50% fall is equally tall at any level, so crashes that started from different heights can be compared.
- **you judge the trend**: a steady growth rate is a straight line, and its slope is the rate. A line that curves upward grows faster and faster; one that bends down is slowing.
- **you compare coins**: the vertical gap between two lines is the ratio of their indexes, so lines that run parallel performed the same over that stretch, however far apart they are.

A log axis cannot show 0 or negative values, which the index never reaches, as prices stay above zero. A linear axis is the better choice for short periods and small moves, within about ±20% of 100, where the two look almost the same, and when you want the gain in points: on the Compare chart, points are dollars of the 100 put in.

<h3 id="about-top100">Top 100</h3>

The 100 largest coins by market cap, as CoinMarketCap lists them now; the line above the table says when they were downloaded. Click a column header to sort; the table keeps your sorting and page for two hours. The numbers are rounded in the table and unrounded in the CSV.

| Column | What it is |
|---|---|
| `name_symbol` | The coin's name and its ticker symbol |
| `price` | The price in US dollars: CoinMarketCap's volume-weighted average over the exchanges it tracks |
| `volume_24h` | The US dollars traded in the last 24 hours |
| `volume_change_24h` | The change of that volume against the 24 hours before, in percent |
| `change_24h`, `change_7d`, `change_30d`, `change_60d`, `change_90d` | The price change in percent over the last 24 hours, 7, 30, 60 and 90 days: rolling periods that end now, not calendar weeks or months |
| `market_cap` | Price × circulating supply, the coins that are out in the market |
| `market_cap_dominance` | The coin's share of the market cap of all cryptocurrencies, in percent |
| `fully_diluted_market_cap` | Price × maximum supply: the market cap if every coin that can ever exist were in circulation. For coins without a maximum, CoinMarketCap uses the total supply |
| `last_updated` | When CoinMarketCap last updated the coin's numbers, in UTC |

The change columns are shaded red for falls and green for rises. The shade follows the rank of each change among the values of all five change columns: the lowest 5% get the deepest red, the highest 5% the deepest green, and values close to zero fade into the page. As the scale follows the spread of the day, compare shades within the table, not from one day to the next.

<h3 id="about-treemap">Treemap</h3>

The same top 100 as rectangles. The area of each rectangle is the coin's market cap, so its share of the whole is its share of the market cap of the top 100. The color is the price change of the last 24 hours, red for falls and green for rises. The color scale is symmetric around 0 and reaches its deepest shades at the larger of the 5th and 95th percentiles of the day's changes, in absolute value; the bar on the right shows that range. A few extreme moves therefore do not wash out the rest, and coins beyond the range get the deepest shade. A coin without a 24h change reads n/a and stays uncolored. Hover over a rectangle for its market cap.

<h3 id="about-calendar">Returns calendar</h3>

The monthly returns of the coin picked in the Timeseries tab, a row per year and a column per month:

```
return(month) = (last close of the month / last close of the month before − 1) × 100
```

The coin's first month has no month before it and stays empty, as do the months to come. The current month is the return so far, up to the latest close, and changes until the month ends.

Returns compound; they do not add up. A year's return is

```
return(year) = ((1 + r₁ / 100) × (1 + r₂ / 100) × … × (1 + r₁₂ / 100) − 1) × 100
```

so +50% in one month and −50% in the next leave −25%, not 0.

The colors are red for losses and green for gains, symmetric around 0, and reach their deepest at the 95th percentile of the coin's monthly returns in absolute value. They are scaled to the coin's own swings, so the same shade means a bigger move for a volatile coin than for a calm one. Reading down a column compares the same month across years; with a dozen years at most, a pattern there can easily be chance, which the Seasonality tab tests.

<h3 id="about-seasonality">Seasonality</h3>

Do some days, weeks, months or years bring better returns than others? The tab answers for the coin picked in the Timeseries tab, for the returns picked above the chart:

| Returns of | Grouped by |
|---|---|
| days | the day of the week, a UTC day from 00:00 to 23:59:59 |
| weeks | the week of the year, Monday to Sunday, numbered as in ISO 8601: week 1 holds the first Thursday of the year, so the first days of January can belong to week 52 or 53 of the year before, and only some years have a week 53 |
| months | the month |
| years | the year of the 4-year cycle of Bitcoin's halvings |

Or a calendar effect of the stock market, its returns against the rest, in two groups:

| Effect | The returns | In the effect |
|---|---|---|
| days, turn of the month | of the days | the last day of a month and the first 3 of the next, when salaries and pension contributions tend to be invested in shares |
| days, Santa rally | of the days | the last 5 days of December, from the 27th, and the first 2 of January, after Yale Hirsch's *Stock Trader's Almanac* of 1972, which counted trading days |
| half-years, Sell in May | of the halves of the year | "Sell in May and go away": May to October, from the close of 30 April to that of 31 October, against November to April, from there to the close of the next 30 April |

Crypto trades every day, so the days of the effects are those of the calendar. The effects were found in shares, and whether they reach crypto is what the tab tests: in Bitcoin's history from 2013 to November 2026, none of the three differs by more than chance usually gives. The turn of the month and the Santa rally compare a few days with many, so their cards and table give the mean of a day, not of the whole stretch.

Each return covers a whole period, from the last close of the period before to the last close of the period:

```
return(period) = (last close of the period / last close of the period before − 1) × 100
```

so a Monday's return is the move from Sunday's close to Monday's, and the monthly returns are those of the Returns calendar. Only complete periods count: the coin's first period, which has none before it, the current one, which has not ended, and the periods next to days missing from the data are left out.

**The halving cycle.** About every four years the reward for mining a Bitcoin block halves, which slows the supply of new coins: in 2012, 2016, 2020 and 2024, all years divisible by 4. Many traders see a 4-year cycle in the market around them. The tab puts each year in it: *Halving year* (2016, 2020, 2024), *Halving + 1* (2017, 2021, 2025), *Halving + 2* (2014, 2018, 2022) and *Halving + 3* (2015, 2019, 2023). The halvings are Bitcoin's, but as the rest of the market tends to follow Bitcoin, the cycle is applied to every coin. With Bitcoin's prices starting in 2013, each year of the cycle has only a handful of returns, too few for firm conclusions.

**Best and worst.** The first card names the groups with the highest and lowest mean return, with their median and how often they rose. The mean is the average return, and one huge month can carry it, as Bitcoin's +454% of November 2013 does for its Novembers; the median, the middle return, is the typical one. When the two disagree, the median is the safer guide. Groups with fewer than half the returns of the others, such as week 53, are left out of the best and the worst, as a group of one or two returns ranks by luck. A calendar effect instead compares its two groups, however few the days of the effect, and the card ends with how the effect is defined. The last point gives the same numbers for all the returns together, to compare each group with.

**Chance.** Any history has a best and a worst group, so the second card asks whether the differences are larger than chance would give. The Kruskal-Wallis test compares the ranks of the returns of the groups rather than their values, so a few extreme returns do not decide it. Its p-value is the probability of differences at least as large as these in a history in which the group made no difference: below 0.05 they are unlikely to be chance alone, above it they could well be. A p-value says nothing about the size of a difference, nor whether it will last. The test takes the returns as independent, which crypto returns are only roughly, as calm and wild stretches come in runs, and the more groups there are, the more one of them stands out by luck: with 52 weeks to choose from, the best week of a coin's history usually looks remarkable. A calendar effect has only two groups, and the test is then the same as the Wilcoxon rank-sum test.

**The chart.** At the top, the mean return of each group as a bar, green for gains and red for losses, with the median as a diamond. At the bottom, the share of the group's returns that were gains, with a dashed line at 50%. Hover over a bar for all the numbers of its group.

**The table** lists the groups in their natural order: the returns counted, the mean and the median, the share up, and the best and the worst return. The mean and the median are shaded red below 0 and green above it, and the share up red below 50% and green above it, more strongly the further they are from the middle. The CSV button downloads it, unrounded.

<h3 id="about-volatility">Volatility</h3>

Is the coin's recent volatility normal, and what may the next days bring? The tab answers for the coin picked in the Timeseries tab, in a chart and, under it, in words in three cards. Everything starts from the daily log returns,

```
r(t) = log(close(t) / close(t−1))
```

which add up over days; the percentages shown are converted back, (e^r − 1) × 100. A coin needs more than a year of history for the tab.

**The windows.** The first card looks at the last 30 days and the second at the move of the last 2 days, unless other days are picked above the chart: *Volatility over* 7, 14, 30, 60 or 90 days, and *Recent move* over 1, 2, 3 or 7 days. The text below uses the defaults. Each window is compared with every past window of the same length, so the verdicts stay fair at any length, but a short window is noisier: the volatility of 7 days has about twice the random error of that of 30 days, so its level jumps around more, while 90 days are steadier and slower to react.

**The last 30 days.** The volatility is the standard deviation of the 30 daily returns, annualized with the 365 days of a crypto year:

```
volatility = sd(r over 30 days) × √365 × 100        in % a year
```

The card compares it with the year before the 30 days, and with every 30-day period in the coin's history: its percentile among them gives the level, *normal* below the 60th, *elevated* to the 85th, *high* to the 95th and *extreme* above. Two tests ask whether the 30 days varied more than the year before: the F test of their variances, which a few extreme days can sway, and the Fligner-Killeen test, which they cannot. When only the F test finds a difference (p < 0.05), a few large days made the month look rough, not the month as a whole. The largest day is measured in standard deviations of the year before it, and the card says how often days moved that many of their own year's standard deviations in the coin's history. Last, the return of the 30 days is placed among all 30-day returns.

**The last 2 days.** Three measures of how rare the move of the last two days is:

1. **History**: the share of all 2-day moves in the coin's history that were as large in the same direction, as times a year.
2. **Against the year before**: the move in standard deviations of the year before it, z = (r₁ + r₂) / (sd × √2), and how often 2-day moves reached as many standard deviations of their own year. Over n days, the sum of the n returns is divided by sd × √n.
3. **GARCH**: a model of how volatility clusters, the most used in finance. Each day's variance is expected from the day before:

```
σ²(t) = ω + α × e(t−1)² + β × σ²(t−1)        e = r − μ
```

so a large move raises the volatility the model expects for the next days, which then fades at the rate β. The daily moves e / σ follow a Student-t distribution, whose fat tails allow more extreme days than the normal distribution. The model is fitted by maximum likelihood to the 4 years before the two days, so it judges them against the volatility it expected without having seen them. The probability of a move at least as large, p, gives *about 1 in 1/p days*. The verdict follows it: *normal* for about once a month or more often (under 30 days), *unusual* for less than monthly but more than once a year (under 365), *rare* for once in 1 to 10 years, and *very rare* beyond. The card also judges the most extreme of the two days alone, as a large move can hide in a 2-day total when the other day went the opposite way. A coin with less than 500 days before the two days has no model, and the verdict comes from the second measure.

**Volume.** The last point of the card compares each day's volume, the US dollars traded, with the median volume of the 30 days before it, whatever window is picked:

```
volume ratio(t) = volume(t) / median(volume(t−30), …, volume(t−1))
```

2 is twice the usual volume of the time and 0.5 half of it. The median keeps a single busy day from raising the bar, and the ratio follows the coin's volume as it grows over the years. How unusual a ratio is comes from the coin's history: the share of days whose own ratio was at least as high, or as low for a quiet day, with the same words and thresholds as for the moves. A large move on unusually high volume had many traders behind it; on normal or low volume it happened in a thinner market, where smaller trades move the price more. Days without volume, which CoinMarketCap has for the earliest days of some coins, are left out.

The history measures say how large a move is; the standard deviations and the model say how large it is given the volatility of the time, as a 5% day is a shock in a calm market and routine in a rough one. The probabilities hold if the model holds: in crashes the tails are often fatter still, so *1 in N days* tends to overstate how rare a move is.

**The next days.** The third card looks ahead with the same model, its variance brought up to the last day. The variance of the next day follows from the last day, and later days fall back toward the model's long-run level at the rate α + β a day:

```
σ²(T+1) = ω + α × e(T)² + β × σ²(T)
σ²(T+h) = σ²∞ + (α + β)^(h−1) × (σ²(T+1) − σ²∞)        σ²∞ = ω / (1 − α − β)
```

The half-life, log(0.5) / log(α + β), is the number of days the volatility takes to get halfway back to that level. The card compares the next day's volatility with it rather than with the 30-day volatility of the first card: with fat tails, the model's standard deviation counts the rare extreme days, which a calm month may not have had, so it runs higher than the volatility measured over 30 days.

The range of the next day comes straight from the model's Student-t distribution. The ranges of the next 7 days come from 50,000 simulated paths of the model, in which a large day raises the volatility of the days after it; the paths start from a fixed seed, so the numbers do not change when the chart is drawn again. A 95% range leaves 2.5% of the outcomes below it and 2.5% above.

The value at risk (VaR) is the loss exceeded on the worst 5% of days, and the expected shortfall (ES) the average loss on those days. The card gives both for the next day, from the model, and for the last 365 days, from the daily returns themselves:

```
VaR = −(5th percentile of the daily returns)        ES = −(average of the returns below it)
```

Losses are price falls in percent. The 95% range and the 95% VaR differ: the range leaves out 2.5% on each side, the VaR 5% on the downside alone, so the VaR is the smaller loss. The last point checks the model's VaR against the last 365 days with the Kupiec test: a well-calibrated VaR is exceeded on about 5% of the days, some 18 a year, and a p-value below 0.05 means it was exceeded more often, so the model understates the risk, or less often, so it overstates it. The forecast assumes that the model holds. It cannot foresee news: its ranges say how far the price usually moves at this level of volatility, not where it will go.

**The chart.** At the top, the 30-day volatility over the whole history, with its median and 95th percentile. In the middle, each of the last 90 days in the standard deviations the model expected, with dashed lines at ±2 and dotted ones at ±4. At the bottom, the last 30 closes and the forecast of the next 7 days: the median close, the middle half of the outcomes (50%) and the 95% range; hover over the median for a day's ranges. The CSV button downloads the data day by day: the daily return, the volume and its ratio, the 30-day volatility, the standard deviation and value at risk the model expected, and the forecast of the days ahead.

<h3 id="about-drawdowns">Drawdowns</h3>

How far is the coin below its all-time high, and how long did its earlier falls take to recover? The tab answers for the coin picked in the Timeseries tab, in a chart, a table and, under them, two cards. It splits the history into **falls**: a fall starts on the last close at an all-time high, the *peak*, goes down to its lowest close, the *trough*, and ends on the first close back at or above the peak. The depth of a fall is

```
fall = (trough / peak − 1) × 100
```

and its days are calendar days: from the peak to the trough, from the trough back to the high, and in all. The highs are those of the history CoinMarketCap has, which for Bitcoin starts on 29 April 2013, so a coin whose history starts below an earlier high counts its first days as a fall.

**Now.** How far the last close is below the all-time high, and the rise it needs to get back there (the formula of the Timeseries tab). The lowest close since the high gives the depth of the current fall so far, which ranks it among all the falls of the history, and the card lists the earlier falls that went at least as deep: how many days they took to get back to their high, from the peak and from the trough. Every earlier fall did get back, as only the last fall can still be open: coins that never recovered from a fall are the coins whose current fall is open. The days of the earlier falls describe the past, not when the current one will end.

**The history.** The falls of 10%, 20% (the default), 30%, 40% or 50% or more, as picked above the chart: how many there were, the deepest, the median fall with the median days to its trough and back to its high, the share of days that closed that far below the high, and the days that closed at a new all-time high.

**The chart.** At the top, the close on a log scale, on which equal distances are equal percentages, with the all-time high so far as a dotted line. At the bottom, how far each close is below that high, with a dashed line at the depth picked. Each fall of that depth or more is shaded from its peak to its recovery, the current one in amber, and its trough carries its rank; hover over a trough for its dates.

**The table** lists the falls, the deepest first, with the rank of the chart; the current fall is in bold and has no recovery yet. The CSV button downloads it, with the dates and prices unrounded.

<h3 id="about-data">Data and updates</h3>

- All prices come from CoinMarketCap and are in US dollars. Days are UTC days.
- The Top 100 and Treemap tabs use CoinMarketCap's market listings. They are downloaded at most every {{refresh_minutes}} minutes and shared by everyone using the app at the time.
- The daily prices are downloaded with the crypto2 package and kept on the server. A coin's history is brought up to date when it is more than {{history_minutes}} minutes old; its newest day is the last one that has ended.
- The list of coins in the search boxes is refreshed every {{coins_hours}} hours and holds the coins that are still traded.
- When CoinMarketCap limits the requests, a chart can take about a minute to appear. When the listings cannot be downloaded, the Top 100 and Treemap tabs say why.
