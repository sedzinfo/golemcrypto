# Build the About tab

Builds what each tab shows and how its numbers are calculated, from
[`get_about_text()`](https://sedzinfo.github.io/golemcrypto/reference/get_about_text.md),
with an example of the linear and log axes of the Compare tab where the
text marks its place.

## Usage

``` r
mod_about_ui(id)
```

## Arguments

- id:

  module namespace id, a string

## Value

`div` of Shiny UI elements

## Examples

``` r
shiny::fluidPage(golemcrypto:::mod_about_ui(id = "about"))
#> <div class="container-fluid">
#>   <div class="about">
#>     <p>Crypto Time Series Analyzer shows the prices of cryptocurrencies from <a href="https://coinmarketcap.com" target="_blank" rel="noopener">CoinMarketCap</a>, in US dollars. This page explains what each tab shows and how its numbers are calculated. The CSV button of each tab downloads the data behind it, unrounded. The app is for exploring market data; it is not investment advice.</p>
#> <p><strong>On this page:</strong> <a href="#about-timeseries">Timeseries</a> · <a href="#about-compare">Compare</a> · <a href="#about-scales">Linear and log scales</a> · <a href="#about-top100">Top 100</a> · <a href="#about-treemap">Treemap</a> · <a href="#about-calendar">Returns calendar</a> · <a href="#about-seasonality">Seasonality</a> · <a href="#about-volatility">Volatility</a> · <a href="#about-drawdowns">Drawdowns</a> · <a href="#about-data">Data and updates</a></p>
#> <h3 id="about-timeseries">Timeseries</h3>
#> <p>The daily prices of one coin, from its first day in CoinMarketCap's data (29 April 2013 at the earliest) to the last day that has ended. Type part of a name or symbol in the search box to find a coin.</p>
#> <p><strong>Candles.</strong> One per day, a UTC day from 00:00 to 23:59:59. The body spans the open and the close, and the thin lines reach the day's high and low. A green candle closed above its open, a red one below it. Hover over a day for its four prices.</p>
#> <p><strong>close</strong> (the orange line) is the last price of each day. Every calculation in the app starts from it.</p>
#> <p><strong>50-day and 200-day average</strong> are simple moving averages of the close:</p>
#> <pre><code>average(t) = (close(t) + close(t−1) + … + close(t−n+1)) / n        n = 50 or 200
#> </code></pre>
#> <p>Each day's value is the mean of the last n closes, that day included, so the first n − 1 days have none, and a coin younger than n days has no line. The averages smooth out the daily swings: a price above its average trades above its recent trend. Traders call the 50-day average crossing above the 200-day one a <em>golden cross</em>, and crossing below it a <em>death cross</em>. Both lag the price by design, the 200-day average more. Crypto trades every day, so 200 days are about six and a half months, not the ten months that 200 trading days make for shares.</p>
#> <p><strong>Volume</strong> is the US dollars of the coin traded that day, on the exchanges CoinMarketCap tracks. Spikes mark unusually busy days. CoinMarketCap has no volume for the earliest days, which show 0; for Bitcoin, until 26 December 2013.</p>
#> <p><strong>From high</strong>, the drawdown, is how far each close is below the highest close up to that day:</p>
#> <pre><code>from high(t) = (close(t) / highest close up to t − 1) × 100
#> </code></pre>
#> <p>It is 0% on a day that closes at a new high, and −50% at half of it. The high is taken over the whole history, so zooming in does not change it. A fall needs a larger rise to recover: from −50% the price has to double (+100%), from −80% rise fivefold (+400%), from −90% tenfold (+900%):</p>
#> <pre><code>rise needed = (100 / (100 + from high) − 1) × 100
#> </code></pre>
#> <p><strong>Indicators.</strong> Two boxes above the chart add two common tools of chart readers. Like the averages, they describe the past and do not predict.</p>
#> <p><em>Bollinger bands</em>, John Bollinger's, are a gray band around the 20-day average (the dotted line), two standard deviations of the last 20 closes above and below it:</p>
#> <pre><code>middle(t) = average of the last 20 closes
#> upper(t) = middle(t) + 2 × sd(last 20 closes)        lower(t) = middle(t) − 2 × sd(last 20 closes)
#> </code></pre>
#> <p>The standard deviation divides by 20, not 19, as Bollinger defined it. The band widens when the coin swings and narrows when it is calm; a long narrow stretch, the <em>squeeze</em>, often comes before a larger move, in either direction. A close outside the band is far from its recent level: with normally distributed closes about 1 in 20 would be, but prices follow trends, so in a strong rise the coin can ride along the upper band for weeks. Crypto trades every day, so 20 days are under three weeks, not the four weeks that 20 trading days make for shares.</p>
#> <p><em>RSI</em>, J. Welles Wilder's relative strength index of 1978, is a panel under the prices, from 0 to 100, of the 14-day balance of rises and falls:</p>
#> <pre><code>RSI(t) = 100 − 100 / (1 + average rise(t) / average fall(t))
#> average rise(t) = (13 × average rise(t−1) + rise(t)) / 14
#> </code></pre>
#> <p>A day's rise is its gain from the close before, or 0 on a fall, and its fall the loss, or 0 on a rise. The first averages are the means of the first 14 days; after that each day counts for 1/14, as Wilder smoothed them. The RSI is 100 when the coin only rose, 0 when it only fell, and 50 when the rises and falls balance. Traders read above 70, the upper dashed line, as <em>overbought</em>, a run up that may pause, and below 30 as <em>oversold</em>; in a strong trend it can stay beyond either for long. Its axis always runs from 0 to 100.</p>
#> <p><strong>Zoom</strong> with the buttons above the chart, from <em>7d</em> (7 days) to <em>all</em>, or the slider under it; the averages and the drawdown always use the whole history. The buttons count back from the right edge of the chart as it is, so after dragging the slider, <em>7d</em> shows the week before the new edge, and <em>all</em> brings back the whole history. Each vertical axis follows the days in view, from their lowest to their highest value, so the candles of a week fill the chart and their lows and highs can be compared; the volume and the drawdown keep 0 in view, and the RSI its axis from 0 to 100. Click a legend entry to hide or show its line.</p>
#> <p><strong>Linear and Log</strong> switch the axis of the prices (see <a href="#about-scales">Linear and log scales</a>). Over the whole history the log axis is the fairer view: on the linear one Bitcoin's first four years, all below $1,200, lie flat next to today's tens of thousands, while on the log axis a 10% move is equally tall in any year.</p>
#> <h3 id="about-compare">Compare</h3>
#> <p>Up to 10 coins on one chart, each starting at 100, so that coins with very different prices can be compared:</p>
#> <pre><code>index(t) = 100 × close(t) / close(t₀)
#> </code></pre>
#> <p>t₀ is the first day, on or after the start date, on which every selected coin has a price; a coin that started trading after the start date moves t₀ to its first day. The chart title shows t₀.</p>
#> <p>The index has no unit: it is the price as a percentage of the price on t₀. Read it as what 100 dollars put into the coin at the close of t₀ would be worth, before fees: 150 means +50% since t₀, 80 means −20%, and 1,000 means ten times as much. The ratio of two lines compares two coins: when A is at 300 and B at 150, A has done twice as well as B since t₀.</p>
#> <p><strong>Relative to.</strong> Pick one of the selected coins as the base, and the chart shows the others relative to it, their relative strength: the ratio of the two lines, so 100 on t₀ again:</p>
#> <pre><code>relative(t) = 100 × index(t) / index of the base(t)
#> </code></pre>
#> <p>A line that rises did better than the base over that stretch, one that falls did worse, and 120 means 20% better since t₀. Ethereum relative to Bitcoin is the ETH/BTC ratio, which traders watch to see whether the rest of the market leads Bitcoin or lags it, scaled to 100 on t₀. The dashed line at 100 is where a coin did as well as the base. On a day the base has no price, its last close before stands in. The CSV file then holds the base and the relative line of each coin next to its normalized close.</p>
#> <p>The average growth per year (the compound annual growth rate) after d days is</p>
#> <pre><code>growth per year = ((index(t) / 100) ^ (365 / d) − 1) × 100
#> </code></pre>
#> <p>For example, an index of 400 after two years (730 days) is +100% a year, as 4 ^ (365 / 730) = 2: the money doubled twice. Crypto trades every day, hence 365 days in a year rather than the about 252 trading days of shares.</p>
#> <h3 id="about-scales">Linear and log scales</h3>
#> <p>The Linear and Log buttons above the Compare chart change how the vertical axis is drawn, not the data.</p>
#> <ul>
#> <li><strong>Linear</strong>: equal distances on the axis are equal differences. 100 → 200 is as tall as 1,000 → 1,100, a rise of 100 points either way, although the first doubled the money and the second added 10%.</li>
#> <li><strong>Log</strong> (logarithmic): equal distances are equal ratios, because each value sits at the height of its logarithm, log₁₀(index). 100 → 200 is as tall as 1,000 → 2,000, as both doubled, and 100 → 1,000 as tall as 1,000 → 10,000. Between powers of ten, plotly may label the gridlines with their first digit only: 2 and 5 after 100 stand for 200 and 500.</li>
#> </ul>
#> 
#>     <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="about-example" style="width:100%;height:340px;"></div>
#>     <p>The same two made-up coins on both axes: one doubles every year, the other grows by 25% a year. On the linear axis the slower one looks flat, and the faster one seems to take off only at the end, although both grow at a steady rate. On the log axis both are straight lines, and the steeper line is the faster growth.</p>
#> <p>A log axis helps when:</p>
#> <ul>
#> <li><strong>the moves are large</strong>: over long periods, or for coins that rose tenfold next to coins that rose by half. On a linear axis the largest line squeezes the others into a flat band at the bottom.</li>
#> <li><strong>percentages matter more than points</strong>: a 50% fall is equally tall at any level, so crashes that started from different heights can be compared.</li>
#> <li><strong>you judge the trend</strong>: a steady growth rate is a straight line, and its slope is the rate. A line that curves upward grows faster and faster; one that bends down is slowing.</li>
#> <li><strong>you compare coins</strong>: the vertical gap between two lines is the ratio of their indexes, so lines that run parallel performed the same over that stretch, however far apart they are.</li>
#> </ul>
#> <p>A log axis cannot show 0 or negative values, which the index never reaches, as prices stay above zero. A linear axis is the better choice for short periods and small moves, within about ±20% of 100, where the two look almost the same, and when you want the gain in points: on the Compare chart, points are dollars of the 100 put in.</p>
#> <h3 id="about-top100">Top 100</h3>
#> <p>The 100 largest coins by market cap, as CoinMarketCap lists them now; the line above the table says when they were downloaded. Click a column header to sort; the table keeps your sorting and page for two hours. The numbers are rounded in the table and unrounded in the CSV.</p>
#> <table>
#> <thead>
#> <tr>
#> <th>Column</th>
#> <th>What it is</th>
#> </tr>
#> </thead>
#> <tbody>
#> <tr>
#> <td><code>name_symbol</code></td>
#> <td>The coin's name and its ticker symbol</td>
#> </tr>
#> <tr>
#> <td><code>price</code></td>
#> <td>The price in US dollars: CoinMarketCap's volume-weighted average over the exchanges it tracks</td>
#> </tr>
#> <tr>
#> <td><code>volume_24h</code></td>
#> <td>The US dollars traded in the last 24 hours</td>
#> </tr>
#> <tr>
#> <td><code>volume_change_24h</code></td>
#> <td>The change of that volume against the 24 hours before, in percent</td>
#> </tr>
#> <tr>
#> <td><code>change_24h</code>, <code>change_7d</code>, <code>change_30d</code>, <code>change_60d</code>, <code>change_90d</code></td>
#> <td>The price change in percent over the last 24 hours, 7, 30, 60 and 90 days: rolling periods that end now, not calendar weeks or months</td>
#> </tr>
#> <tr>
#> <td><code>market_cap</code></td>
#> <td>Price × circulating supply, the coins that are out in the market</td>
#> </tr>
#> <tr>
#> <td><code>market_cap_dominance</code></td>
#> <td>The coin's share of the market cap of all cryptocurrencies, in percent</td>
#> </tr>
#> <tr>
#> <td><code>fully_diluted_market_cap</code></td>
#> <td>Price × maximum supply: the market cap if every coin that can ever exist were in circulation. For coins without a maximum, CoinMarketCap uses the total supply</td>
#> </tr>
#> <tr>
#> <td><code>last_updated</code></td>
#> <td>When CoinMarketCap last updated the coin's numbers, in UTC</td>
#> </tr>
#> </tbody>
#> </table>
#> <p>The change columns are shaded red for falls and green for rises. The shade follows the rank of each change among the values of all five change columns: the lowest 5% get the deepest red, the highest 5% the deepest green, and values close to zero fade into the page. As the scale follows the spread of the day, compare shades within the table, not from one day to the next.</p>
#> <h3 id="about-treemap">Treemap</h3>
#> <p>The same top 100 as rectangles. The area of each rectangle is the coin's market cap, so its share of the whole is its share of the market cap of the top 100. The color is the price change of the last 24 hours, red for falls and green for rises. The color scale is symmetric around 0 and reaches its deepest shades at the larger of the 5th and 95th percentiles of the day's changes, in absolute value; the bar on the right shows that range. A few extreme moves therefore do not wash out the rest, and coins beyond the range get the deepest shade. A coin without a 24h change reads n/a and stays uncolored. Hover over a rectangle for its market cap.</p>
#> <h3 id="about-calendar">Returns calendar</h3>
#> <p>The monthly returns of the coin picked in the Timeseries tab, a row per year and a column per month:</p>
#> <pre><code>return(month) = (last close of the month / last close of the month before − 1) × 100
#> </code></pre>
#> <p>The coin's first month has no month before it and stays empty, as do the months to come. The current month is the return so far, up to the latest close, and changes until the month ends.</p>
#> <p>Returns compound; they do not add up. A year's return is</p>
#> <pre><code>return(year) = ((1 + r₁ / 100) × (1 + r₂ / 100) × … × (1 + r₁₂ / 100) − 1) × 100
#> </code></pre>
#> <p>so +50% in one month and −50% in the next leave −25%, not 0.</p>
#> <p>The colors are red for losses and green for gains, symmetric around 0, and reach their deepest at the 95th percentile of the coin's monthly returns in absolute value. They are scaled to the coin's own swings, so the same shade means a bigger move for a volatile coin than for a calm one. Reading down a column compares the same month across years; with a dozen years at most, a pattern there can easily be chance, which the Seasonality tab tests.</p>
#> <h3 id="about-seasonality">Seasonality</h3>
#> <p>Do some days, weeks, months or years bring better returns than others? The tab answers for the coin picked in the Timeseries tab, for the returns picked above the chart:</p>
#> <table>
#> <thead>
#> <tr>
#> <th>Returns of</th>
#> <th>Grouped by</th>
#> </tr>
#> </thead>
#> <tbody>
#> <tr>
#> <td>days</td>
#> <td>the day of the week, a UTC day from 00:00 to 23:59:59</td>
#> </tr>
#> <tr>
#> <td>weeks</td>
#> <td>the week of the year, Monday to Sunday, numbered as in ISO 8601: week 1 holds the first Thursday of the year, so the first days of January can belong to week 52 or 53 of the year before, and only some years have a week 53</td>
#> </tr>
#> <tr>
#> <td>months</td>
#> <td>the month</td>
#> </tr>
#> <tr>
#> <td>years</td>
#> <td>the year of the 4-year cycle of Bitcoin's halvings</td>
#> </tr>
#> </tbody>
#> </table>
#> <p>Or a calendar effect of the stock market, its returns against the rest, in two groups:</p>
#> <table>
#> <thead>
#> <tr>
#> <th>Effect</th>
#> <th>The returns</th>
#> <th>In the effect</th>
#> </tr>
#> </thead>
#> <tbody>
#> <tr>
#> <td>days, turn of the month</td>
#> <td>of the days</td>
#> <td>the last day of a month and the first 3 of the next, when salaries and pension contributions tend to be invested in shares</td>
#> </tr>
#> <tr>
#> <td>days, Santa rally</td>
#> <td>of the days</td>
#> <td>the last 5 days of December, from the 27th, and the first 2 of January, after Yale Hirsch's <em>Stock Trader's Almanac</em> of 1972, which counted trading days</td>
#> </tr>
#> <tr>
#> <td>half-years, Sell in May</td>
#> <td>of the halves of the year</td>
#> <td>&quot;Sell in May and go away&quot;: May to October, from the close of 30 April to that of 31 October, against November to April, from there to the close of the next 30 April</td>
#> </tr>
#> </tbody>
#> </table>
#> <p>Crypto trades every day, so the days of the effects are those of the calendar. The effects were found in shares, and whether they reach crypto is what the tab tests: in Bitcoin's history from 2013 to November 2026, none of the three differs by more than chance usually gives. The turn of the month and the Santa rally compare a few days with many, so their cards and table give the mean of a day, not of the whole stretch.</p>
#> <p>Each return covers a whole period, from the last close of the period before to the last close of the period:</p>
#> <pre><code>return(period) = (last close of the period / last close of the period before − 1) × 100
#> </code></pre>
#> <p>so a Monday's return is the move from Sunday's close to Monday's, and the monthly returns are those of the Returns calendar. Only complete periods count: the coin's first period, which has none before it, the current one, which has not ended, and the periods next to days missing from the data are left out.</p>
#> <p><strong>The halving cycle.</strong> About every four years the reward for mining a Bitcoin block halves, which slows the supply of new coins: in 2012, 2016, 2020 and 2024, all years divisible by 4. Many traders see a 4-year cycle in the market around them. The tab puts each year in it: <em>Halving year</em> (2016, 2020, 2024), <em>Halving + 1</em> (2017, 2021, 2025), <em>Halving + 2</em> (2014, 2018, 2022) and <em>Halving + 3</em> (2015, 2019, 2023). The halvings are Bitcoin's, but as the rest of the market tends to follow Bitcoin, the cycle is applied to every coin. With Bitcoin's prices starting in 2013, each year of the cycle has only a handful of returns, too few for firm conclusions.</p>
#> <p><strong>Best and worst.</strong> The first card names the groups with the highest and lowest mean return, with their median and how often they rose. The mean is the average return, and one huge month can carry it, as Bitcoin's +454% of November 2013 does for its Novembers; the median, the middle return, is the typical one. When the two disagree, the median is the safer guide. Groups with fewer than half the returns of the others, such as week 53, are left out of the best and the worst, as a group of one or two returns ranks by luck. A calendar effect instead compares its two groups, however few the days of the effect, and the card ends with how the effect is defined. The last point gives the same numbers for all the returns together, to compare each group with.</p>
#> <p><strong>Chance.</strong> Any history has a best and a worst group, so the second card asks whether the differences are larger than chance would give. The Kruskal-Wallis test compares the ranks of the returns of the groups rather than their values, so a few extreme returns do not decide it. Its p-value is the probability of differences at least as large as these in a history in which the group made no difference: below 0.05 they are unlikely to be chance alone, above it they could well be. A p-value says nothing about the size of a difference, nor whether it will last. The test takes the returns as independent, which crypto returns are only roughly, as calm and wild stretches come in runs, and the more groups there are, the more one of them stands out by luck: with 52 weeks to choose from, the best week of a coin's history usually looks remarkable. A calendar effect has only two groups, and the test is then the same as the Wilcoxon rank-sum test.</p>
#> <p><strong>The chart.</strong> At the top, the mean return of each group as a bar, green for gains and red for losses, with the median as a diamond. At the bottom, the share of the group's returns that were gains, with a dashed line at 50%. Hover over a bar for all the numbers of its group.</p>
#> <p><strong>The table</strong> lists the groups in their natural order: the returns counted, the mean and the median, the share up, and the best and the worst return. The mean and the median are shaded red below 0 and green above it, and the share up red below 50% and green above it, more strongly the further they are from the middle. The CSV button downloads it, unrounded.</p>
#> <h3 id="about-volatility">Volatility</h3>
#> <p>Is the coin's recent volatility normal, and what may the next days bring? The tab answers for the coin picked in the Timeseries tab, in a chart and, under it, in words in three cards. Everything starts from the daily log returns,</p>
#> <pre><code>r(t) = log(close(t) / close(t−1))
#> </code></pre>
#> <p>which add up over days; the percentages shown are converted back, (e^r − 1) × 100. A coin needs more than a year of history for the tab.</p>
#> <p><strong>The windows.</strong> The first card looks at the last 30 days and the second at the move of the last 2 days, unless other days are picked above the chart: <em>Volatility over</em> 7, 14, 30, 60 or 90 days, and <em>Recent move</em> over 1, 2, 3 or 7 days. The text below uses the defaults. Each window is compared with every past window of the same length, so the verdicts stay fair at any length, but a short window is noisier: the volatility of 7 days has about twice the random error of that of 30 days, so its level jumps around more, while 90 days are steadier and slower to react.</p>
#> <p><strong>The last 30 days.</strong> The volatility is the standard deviation of the 30 daily returns, annualized with the 365 days of a crypto year:</p>
#> <pre><code>volatility = sd(r over 30 days) × √365 × 100        in % a year
#> </code></pre>
#> <p>The card compares it with the year before the 30 days, and with every 30-day period in the coin's history: its percentile among them gives the level, <em>normal</em> below the 60th, <em>elevated</em> to the 85th, <em>high</em> to the 95th and <em>extreme</em> above. Two tests ask whether the 30 days varied more than the year before: the F test of their variances, which a few extreme days can sway, and the Fligner-Killeen test, which they cannot. When only the F test finds a difference (p &lt; 0.05), a few large days made the month look rough, not the month as a whole. The largest day is measured in standard deviations of the year before it, and the card says how often days moved that many of their own year's standard deviations in the coin's history. Last, the return of the 30 days is placed among all 30-day returns.</p>
#> <p><strong>The last 2 days.</strong> Three measures of how rare the move of the last two days is:</p>
#> <ol>
#> <li><strong>History</strong>: the share of all 2-day moves in the coin's history that were as large in the same direction, as times a year.</li>
#> <li><strong>Against the year before</strong>: the move in standard deviations of the year before it, z = (r₁ + r₂) / (sd × √2), and how often 2-day moves reached as many standard deviations of their own year. Over n days, the sum of the n returns is divided by sd × √n.</li>
#> <li><strong>GARCH</strong>: a model of how volatility clusters, the most used in finance. Each day's variance is expected from the day before:</li>
#> </ol>
#> <pre><code>σ²(t) = ω + α × e(t−1)² + β × σ²(t−1)        e = r − μ
#> </code></pre>
#> <p>so a large move raises the volatility the model expects for the next days, which then fades at the rate β. The daily moves e / σ follow a Student-t distribution, whose fat tails allow more extreme days than the normal distribution. The model is fitted by maximum likelihood to the 4 years before the two days, so it judges them against the volatility it expected without having seen them. The probability of a move at least as large, p, gives <em>about 1 in 1/p days</em>. The verdict follows it: <em>normal</em> for about once a month or more often (under 30 days), <em>unusual</em> for less than monthly but more than once a year (under 365), <em>rare</em> for once in 1 to 10 years, and <em>very rare</em> beyond. The card also judges the most extreme of the two days alone, as a large move can hide in a 2-day total when the other day went the opposite way. A coin with less than 500 days before the two days has no model, and the verdict comes from the second measure.</p>
#> <p><strong>Volume.</strong> The last point of the card compares each day's volume, the US dollars traded, with the median volume of the 30 days before it, whatever window is picked:</p>
#> <pre><code>volume ratio(t) = volume(t) / median(volume(t−30), …, volume(t−1))
#> </code></pre>
#> <p>2 is twice the usual volume of the time and 0.5 half of it. The median keeps a single busy day from raising the bar, and the ratio follows the coin's volume as it grows over the years. How unusual a ratio is comes from the coin's history: the share of days whose own ratio was at least as high, or as low for a quiet day, with the same words and thresholds as for the moves. A large move on unusually high volume had many traders behind it; on normal or low volume it happened in a thinner market, where smaller trades move the price more. Days without volume, which CoinMarketCap has for the earliest days of some coins, are left out.</p>
#> <p>The history measures say how large a move is; the standard deviations and the model say how large it is given the volatility of the time, as a 5% day is a shock in a calm market and routine in a rough one. The probabilities hold if the model holds: in crashes the tails are often fatter still, so <em>1 in N days</em> tends to overstate how rare a move is.</p>
#> <p><strong>The next days.</strong> The third card looks ahead with the same model, its variance brought up to the last day. The variance of the next day follows from the last day, and later days fall back toward the model's long-run level at the rate α + β a day:</p>
#> <pre><code>σ²(T+1) = ω + α × e(T)² + β × σ²(T)
#> σ²(T+h) = σ²∞ + (α + β)^(h−1) × (σ²(T+1) − σ²∞)        σ²∞ = ω / (1 − α − β)
#> </code></pre>
#> <p>The half-life, log(0.5) / log(α + β), is the number of days the volatility takes to get halfway back to that level. The card compares the next day's volatility with it rather than with the 30-day volatility of the first card: with fat tails, the model's standard deviation counts the rare extreme days, which a calm month may not have had, so it runs higher than the volatility measured over 30 days.</p>
#> <p>The range of the next day comes straight from the model's Student-t distribution. The ranges of the next 7 days come from 50,000 simulated paths of the model, in which a large day raises the volatility of the days after it; the paths start from a fixed seed, so the numbers do not change when the chart is drawn again. A 95% range leaves 2.5% of the outcomes below it and 2.5% above.</p>
#> <p>The value at risk (VaR) is the loss exceeded on the worst 5% of days, and the expected shortfall (ES) the average loss on those days. The card gives both for the next day, from the model, and for the last 365 days, from the daily returns themselves:</p>
#> <pre><code>VaR = −(5th percentile of the daily returns)        ES = −(average of the returns below it)
#> </code></pre>
#> <p>Losses are price falls in percent. The 95% range and the 95% VaR differ: the range leaves out 2.5% on each side, the VaR 5% on the downside alone, so the VaR is the smaller loss. The last point checks the model's VaR against the last 365 days with the Kupiec test: a well-calibrated VaR is exceeded on about 5% of the days, some 18 a year, and a p-value below 0.05 means it was exceeded more often, so the model understates the risk, or less often, so it overstates it. The forecast assumes that the model holds. It cannot foresee news: its ranges say how far the price usually moves at this level of volatility, not where it will go.</p>
#> <p><strong>The chart.</strong> At the top, the 30-day volatility over the whole history, with its median and 95th percentile. In the middle, each of the last 90 days in the standard deviations the model expected, with dashed lines at ±2 and dotted ones at ±4. At the bottom, the last 30 closes and the forecast of the next 7 days: the median close, the middle half of the outcomes (50%) and the 95% range; hover over the median for a day's ranges. The CSV button downloads the data day by day: the daily return, the volume and its ratio, the 30-day volatility, the standard deviation and value at risk the model expected, and the forecast of the days ahead.</p>
#> <h3 id="about-drawdowns">Drawdowns</h3>
#> <p>How far is the coin below its all-time high, and how long did its earlier falls take to recover? The tab answers for the coin picked in the Timeseries tab, in a chart, a table and, under them, two cards. It splits the history into <strong>falls</strong>: a fall starts on the last close at an all-time high, the <em>peak</em>, goes down to its lowest close, the <em>trough</em>, and ends on the first close back at or above the peak. The depth of a fall is</p>
#> <pre><code>fall = (trough / peak − 1) × 100
#> </code></pre>
#> <p>and its days are calendar days: from the peak to the trough, from the trough back to the high, and in all. The highs are those of the history CoinMarketCap has, which for Bitcoin starts on 29 April 2013, so a coin whose history starts below an earlier high counts its first days as a fall.</p>
#> <p><strong>Now.</strong> How far the last close is below the all-time high, and the rise it needs to get back there (the formula of the Timeseries tab). The lowest close since the high gives the depth of the current fall so far, which ranks it among all the falls of the history, and the card lists the earlier falls that went at least as deep: how many days they took to get back to their high, from the peak and from the trough. Every earlier fall did get back, as only the last fall can still be open: coins that never recovered from a fall are the coins whose current fall is open. The days of the earlier falls describe the past, not when the current one will end.</p>
#> <p><strong>The history.</strong> The falls of 10%, 20% (the default), 30%, 40% or 50% or more, as picked above the chart: how many there were, the deepest, the median fall with the median days to its trough and back to its high, the share of days that closed that far below the high, and the days that closed at a new all-time high.</p>
#> <p><strong>The chart.</strong> At the top, the close on a log scale, on which equal distances are equal percentages, with the all-time high so far as a dotted line. At the bottom, how far each close is below that high, with a dashed line at the depth picked. Each fall of that depth or more is shaded from its peak to its recovery, the current one in amber, and its trough carries its rank; hover over a trough for its dates.</p>
#> <p><strong>The table</strong> lists the falls, the deepest first, with the rank of the chart; the current fall is in bold and has no recovery yet. The CSV button downloads it, with the dates and prices unrounded.</p>
#> <h3 id="about-data">Data and updates</h3>
#> <ul>
#> <li>All prices come from CoinMarketCap and are in US dollars. Days are UTC days.</li>
#> <li>The Top 100 and Treemap tabs use CoinMarketCap's market listings. They are downloaded at most every 10 minutes and shared by everyone using the app at the time.</li>
#> <li>The daily prices are downloaded with the crypto2 package and kept on the server. A coin's history is brought up to date when it is more than 60 minutes old; its newest day is the last one that has ended.</li>
#> <li>The list of coins in the search boxes is refreshed every 24 hours and holds the coins that are still traded.</li>
#> <li>When CoinMarketCap limits the requests, a chart can take about a minute to appear. When the listings cannot be downloaded, the Top 100 and Treemap tabs say why.</li>
#> </ul>
#> 
#>   </div>
#> </div>
```
