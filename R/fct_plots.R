##########################################################################################
# RANGE BUTTONS
##########################################################################################
#' @title Date range buttons of the timeseries chart
#' @description Lists the range buttons of the rangeselector of the timeseries chart.
#' @details The labels are short, so that the row fits the width of a phone.
#' @return list of the buttons, each a list for a plotly \code{rangeselector}
#' @noRd
#' @examples
#' \dontrun{
#' vapply(range_buttons, function(button) button$step, character(1))
#' }
range_buttons <- list(
  list(count = 1, label = "1y", step = "year", stepmode = "backward"),
  list(count = 1, label = "YTD", step = "year", stepmode = "todate"),
  list(count = 6, label = "6m", step = "month", stepmode = "backward"),
  list(count = 3, label = "3m", step = "month", stepmode = "backward"),
  list(count = 1, label = "1m", step = "month", stepmode = "backward"),
  list(count = 7, label = "7d", step = "day", stepmode = "backward"),
  list(step = "all")
)
##########################################################################################
# AVERAGE COLORS
##########################################################################################
#' @title Colors of the moving average lines
#' @description Lists the colors of the moving average lines, in the order of the averages.
#' @details Blue and purple come first, which stand out from the orange close
#' line, the green and red candles and the green volume, in light and dark mode.
#' @return character vector of four hex colors
#' @noRd
#' @examples
#' \dontrun{
#' average_colors
#' }
average_colors <- c("#3b82f6", "#a855f7", "#14b8a6", "#eab308")
##########################################################################################
# PLOT THE CANDLESTICK CHART OF A COIN
##########################################################################################
#' @title Plot the candlestick chart of a coin
#' @description Plots the daily open, high, low and close prices, with a line through the close, its moving averages, date range buttons and a range slider.
#' @details Underneath, smaller charts show the trading volume and the
#' drawdown: how far the price is below its all-time high so far, in percent,
#' \deqn{d_t = \left(\frac{P_t}{\max_{s \le t} P_s} - 1\right) \times 100}
#' where \eqn{P_t} is the close of day \eqn{t}. A click on a legend entry hides or shows that line.
#' On request, the Bollinger bands are drawn around the prices, and a panel of the
#' relative strength index, whose axis always runs from 0 to 100, right under them.
#'
#' The vertical axes follow the days in view: zoomed in, each runs from the
#' lowest to the highest value of those days, so a week's candles fill the
#' chart instead of lying flat on an axis that reaches up to the all-time
#' high. The Linear and Log buttons switch the axis of the prices; on the log
#' axis equal distances are equal percentages, which suits the whole history.
#' @param history price history of one coin from [get_history()]; the averages and the drawdown use the whole history, so pass all of it and zoom with the range buttons
#' @param mode `"light"` (the default) or `"dark"`, to suit a light or dark page
#' @param averages days of the moving averages to draw (see [compute_moving_average()]), or `NULL` for none
#' @param show_drawdown `TRUE` to add the drawdown chart (see [compute_drawdown()])
#' @param bollinger `TRUE` to add the 20-day Bollinger bands to the prices (see [compute_bollinger_bands()])
#' @param show_rsi `TRUE` to add a chart of the 14-day relative strength index under the prices (see [compute_rsi()]), with dashed lines at 30 and 70
#' @return plotly object
#' @importFrom plotly plot_ly add_lines layout subplot config
#' @importFrom htmlwidgets onRender
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:299,
#'   close = 100 * exp(cumsum(rnorm(300, mean = 0.001, sd = 0.02)))
#' )
#' prices$open <- prices$close * 0.99
#' prices$high <- prices$close * 1.02
#' prices$low <- prices$close * 0.97
#' prices$volume <- 1e6
#' plot_timeseries(history = prices)
#' # shorter averages, and no drawdown chart
#' plot_timeseries(
#'   history = prices,
#'   averages = c(20, 100),
#'   show_drawdown = FALSE
#' )
#' # with the Bollinger bands and the RSI
#' plot_timeseries(history = prices, bollinger = TRUE, show_rsi = TRUE)
plot_timeseries <- function(history, mode = "light", averages = c(50, 200), show_drawdown = TRUE,
                            bollinger = FALSE, show_rsi = FALSE) {
  check_one(history = history)
  # 8 digits are more than the chart can show, and keep the page small
  prices <- c("open", "high", "low", "close")
  history[prices] <- lapply(history[prices], signif, digits = 8)
  # the candles show their open, high, low and close on hover by themselves
  price <- plotly::plot_ly(history,
    x = history$timestamp,
    open = history$open,
    high = history$high,
    low = history$low,
    close = history$close,
    yaxis = "y",
    name = "Range",
    type = "candlestick"
  ) %>%
    plotly::add_lines(
      x = history$timestamp,
      y = history$close,
      line = list(width = 1, color = "#ff7f0e"),
      inherit = FALSE,
      name = "close",
      hovertemplate = "%{x}<br>Close: $%{y:,.6~g}<extra></extra>"
    )
  for (i in seq_along(averages)) {
    price <- plotly::add_lines(price,
      x = history$timestamp,
      y = signif(compute_moving_average(close = history$close, days = averages[i]), 8),
      line = list(width = 1.5, color = average_colors[(i - 1) %% length(average_colors) + 1]),
      inherit = FALSE,
      name = paste0(averages[i], "-day average"),
      hovertemplate = paste0("%{x}<br>", averages[i], "-day average: $%{y:,.6~g}<extra></extra>")
    )
  }
  if (bollinger) {
    bands <- signif(compute_bollinger_bands(close = history$close), 8)
    band_line <- list(width = 1, color = "#64748b")
    # one legend entry for the three lines, which hide and show together; the lower band fills up
    # to the upper one
    price <- price %>%
      plotly::add_lines(
        x = history$timestamp, y = bands$upper, line = band_line, inherit = FALSE,
        name = "Bollinger bands", legendgroup = "bollinger",
        hovertemplate = "%{x}<br>Upper band: $%{y:,.6~g}<extra></extra>"
      ) %>%
      plotly::add_lines(
        x = history$timestamp, y = bands$lower, line = band_line, inherit = FALSE,
        fill = "tonexty", fillcolor = "rgba(100,116,139,0.12)",
        name = "Bollinger bands", legendgroup = "bollinger", showlegend = FALSE,
        hovertemplate = "%{x}<br>Lower band: $%{y:,.6~g}<extra></extra>"
      ) %>%
      plotly::add_lines(
        x = history$timestamp, y = bands$middle, line = c(band_line, list(dash = "dot")), inherit = FALSE,
        name = "Bollinger bands", legendgroup = "bollinger", showlegend = FALSE,
        hovertemplate = "%{x}<br>20-day average: $%{y:,.6~g}<extra></extra>"
      )
  }
  price <- price %>%
    plotly::layout(
      # the prices and the day in full on hover: with years in view plotly shows only the month
      yaxis = list(title = "USD", hoverformat = ",.6~g"),
      xaxis = list(
        title = "Date",
        hoverformat = "%Y-%m-%d",
        rangeslider = list(type = "date", visible = TRUE),
        rangeselector = c(generate_button_colors(mode = mode), list(buttons = range_buttons, y = 1.01, yanchor = "bottom"))
      )
    )
  volume <- plotly::plot_ly(
    x = history$timestamp,
    y = history$volume,
    type = "scatter",
    mode = "lines",
    line = list(color = "#2ca02c"),
    name = "Volume"
  ) %>%
    # no axis title: the legend names the panel, and on a short panel the titles run into each other
    plotly::layout(yaxis = list(title = ""))
  panels <- list(price, volume)
  heights <- c(0.8, 0.2)
  if (show_drawdown) {
    from_high <- plotly::plot_ly(
      x = history$timestamp,
      y = round(compute_drawdown(close = history$close), 2),
      type = "scatter",
      mode = "lines",
      fill = "tozeroy",
      line = list(width = 1, color = generate_change_colors(strength = 1, gain = FALSE)),
      fillcolor = generate_change_colors(strength = 0.2, gain = FALSE),
      name = "From high",
      hovertemplate = "%{x}<br>From high: %{y:.1f}%<extra></extra>"
    ) %>%
      plotly::layout(yaxis = list(title = "", ticksuffix = "%"))
    panels <- c(panels, list(from_high))
    heights <- c(0.65, 0.15, 0.2)
  }
  if (show_rsi) {
    strength <- plotly::plot_ly(
      x = history$timestamp,
      y = round(compute_rsi(close = history$close), 1),
      type = "scatter",
      mode = "lines",
      line = list(width = 1, color = average_colors[3]),
      name = "RSI (14 days)",
      hovertemplate = "%{x}<br>RSI: %{y:.1f}<extra></extra>"
    ) %>%
      # always 0 to 100: fit_y_axes.js leaves an axis of a fixed range alone
      plotly::layout(yaxis = list(title = "", range = c(0, 100), fixedrange = TRUE, tickvals = c(30, 70)))
    # under the prices, from their share of the height
    panels <- c(panels[1], list(strength), panels[-1])
    heights <- c(heights[1] - 0.18, 0.18, heights[-1])
  }
  chart <- plotly::subplot(panels, heights = heights, nrows = length(panels), shareX = TRUE, titleY = TRUE)
  if (show_rsi) {
    # overbought above 70 and oversold below 30; set directly, as layout() drops a list of shapes
    # without names
    chart$x$layout$shapes <- lapply(c(30, 70), function(level) {
      list(
        type = "line", xref = "paper", x0 = 0, x1 = 1, yref = "y2", y0 = level, y1 = level,
        line = list(width = 1, dash = "dash", color = generate_text_color(mode = mode))
      )
    })
  }
  result <- chart %>%
    plotly::layout(
      # three rows above the chart, at distances in pixels, so that they fit a phone and stay apart
      # at any height of the chart: plotly's toolbar, which a phone always shows, the title with the
      # Linear and Log buttons at its right, and the range buttons
      title = list(
        text = unique(history$name), x = 0.01, xanchor = "left",
        y = 1, yanchor = "top", yref = "container", pad = list(t = 45)
      ),
      # the legend makes its own room under the slider
      margin = list(t = 94, b = 0),
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      updatemenus = list(list(
        type = "buttons",
        direction = "right",
        # above the range buttons, which take the width of a phone
        x = 1,
        xanchor = "right",
        y = 1,
        yanchor = "bottom",
        pad = list(b = 28),
        # the colors of the range buttons; the text takes the mode's from plot_theme(). plotly
        # paints the active button its own light color, which apps.css darkens in dark mode
        bgcolor = generate_button_colors(mode = mode)$bgcolor,
        buttons = list(
          list(label = "Linear", method = "relayout", args = list("yaxis.type", "linear")),
          list(label = "Log", method = "relayout", args = list("yaxis.type", "log"))
        )
      ))
    ) %>%
    # without the tools that select points, which do nothing here, the toolbar fits the narrowest phones
    plotly::config(modeBarButtonsToRemove = c("select2d", "lasso2d")) %>%
    plot_theme(mode = mode) %>%
    compact_traces() %>%
    htmlwidgets::onRender(paste(readLines(app_sys("js/fit_y_axes.js"), warn = FALSE), collapse = "\n"))
  return(result)
}
##########################################################################################
# COMPARE CHART
##########################################################################################
#' @title Plot normalized close prices
#' @description Plots one line per coin, with buttons that switch the y axis between a linear and a log scale.
#' @param prices prices from [compute_normalized_prices()]
#' @param base `NULL` for the normalized prices, or the `name_symbol` of the coin that `prices`, from [compute_relative_prices()], are relative to, for the title and a dashed line at 100, where a coin did as well as the base
#' @inheritParams plot_timeseries
#' @return plotly object
#' @importFrom plotly plot_ly layout
#' @export
#' @examples
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = rep(
#'     c("Bitcoin (BTC)", "Ethereum (ETH)", "Solana (SOL)"),
#'     each = 100
#'   ),
#'   timestamp = rep(as.Date("2024-01-01") + 0:99, 3),
#'   close = 100 * exp(
#'     as.vector(replicate(3, cumsum(rnorm(100, mean = 0.001, sd = 0.02))))
#'   )
#' )
#' plot_compare(prices = compute_normalized_prices(history = history))
#' # against Bitcoin
#' plot_compare(
#'   prices = compute_relative_prices(
#'     prices = compute_normalized_prices(history = history),
#'     base = "Bitcoin (BTC)"
#'   ),
#'   base = "Bitcoin (BTC)"
#' )
plot_compare <- function(prices, mode = "light", base = NULL) {
  start_date <- min(prices$timestamp)
  if (is.null(base)) {
    title <- paste0("Normalized close (", start_date, " = 100)")
  } else {
    # the start is in a small line under the title: a longer title would run off a phone
    title <- paste0("Relative to ", base, "<br><sup>Above 100: better than the base since ", start_date, "</sup>")
  }
  chart <- plotly::plot_ly(prices,
    x = ~timestamp,
    y = ~index,
    color = ~name_symbol,
    type = "scatter",
    mode = "lines",
    hovertemplate = "%{x}<br>%{y:.2f}"
  ) %>%
    plotly::layout(
      # three rows above the chart, at distances in pixels, so that they fit a phone and stay apart
      # at any height of the chart: plotly's toolbar, which a phone always shows, the title, with a
      # second line when there is a base, and the buttons
      title = list(
        text = title, x = 0.01, xanchor = "left",
        # plotly draws a title of several lines 12 pixels higher
        y = 1, yanchor = "top", yref = "container", pad = list(t = if (is.null(base)) 32 else 44)
      ),
      margin = list(t = if (is.null(base)) 90 else 110),
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      # the day in full on hover: with years in view plotly shows only the month
      xaxis = list(title = "Date", hoverformat = "%Y-%m-%d"),
      yaxis = list(title = if (is.null(base)) "Index" else paste("Relative to", base)),
      updatemenus = list(list(
        type = "buttons",
        direction = "right",
        x = 0,
        xanchor = "left",
        y = 1,
        yanchor = "bottom",
        pad = list(b = 6),
        # the colors of the range buttons of Timeseries; the text takes the mode's from
        # plot_theme(). plotly paints the active button its own light color, which apps.css
        # darkens in dark mode
        bgcolor = generate_button_colors(mode = mode)$bgcolor,
        buttons = list(
          list(label = "Linear", method = "relayout", args = list("yaxis.type", "linear")),
          list(label = "Log", method = "relayout", args = list("yaxis.type", "log"))
        )
      ))
    )
  if (!is.null(base)) {
    # set directly: layout() merges with modifyList(), which drops a list of shapes without names
    chart$x$layout$shapes <- list(list(
      type = "line", xref = "paper", x0 = 0, x1 = 1, y0 = 100, y1 = 100,
      line = list(width = 1, dash = "dash", color = generate_text_color(mode = mode))
    ))
  }
  result <- chart %>%
    plot_theme(mode = mode) %>%
    compact_traces()
  return(result)
}
##########################################################################################
# SCALES CHART
##########################################################################################
#' @title Plot linear and log axes side by side
#' @description Plots an example for the About tab: two made-up coins that grow at steady rates, on a linear axis and on a log axis.
#' @details One coin doubles every year and the other grows by 25% a year. On the
#' log axis both are straight lines, and the steeper line is the faster growth.
#' @inheritParams plot_timeseries
#' @return plotly object
#' @keywords internal
#' @examples
#' golemcrypto:::plot_scales()
plot_scales <- function(mode = "light") {
  years <- seq(0, 5, by = 1 / 12)
  coins <- list("Doubles every year" = 100 * 2^years, "+25% a year" = 100 * 1.25^years)
  panel <- function(type) {
    p <- plotly::plot_ly()
    for (i in seq_along(coins)) {
      p <- plotly::add_lines(p,
        x = years,
        y = coins[[i]],
        name = names(coins)[i],
        legendgroup = names(coins)[i],
        # one legend entry per coin for both panels
        showlegend = type == "linear",
        line = list(color = average_colors[i]),
        hovertemplate = "Year %{x:.1f}<br>Index %{y:,.0f}<extra></extra>"
      )
    }
    yaxis <- list(type = type, title = if (type == "linear") "Index" else "")
    # a gridline at every doubling, equally far apart on the log axis
    if (type == "log") yaxis$tickvals <- 100 * 2^(0:5)
    plotly::layout(p, xaxis = list(title = "Years"), yaxis = yaxis)
  }
  title <- function(text, x) {
    list(text = text, x = x, y = 1, xref = "paper", yref = "paper", xanchor = "center", yanchor = "bottom", showarrow = FALSE)
  }
  result <- plotly::subplot(panel("linear"), panel("log"), titleX = TRUE, titleY = TRUE, margin = 0.07) %>%
    plotly::layout(
      # above the panel titles, clear of the axis titles under the panels
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 1.12, yanchor = "bottom"),
      annotations = list(title("Linear axis", 0.215), title("Log axis", 0.785)),
      margin = list(t = 80)
    ) %>%
    # an illustration: no zoom or download buttons, which would cover the panel titles
    plotly::config(displayModeBar = FALSE) %>%
    plot_theme(mode = mode)
  return(result)
}
##########################################################################################
# TREEMAP
##########################################################################################
#' @title Plot the treemap of the top 100 coins
#' @description Plots each coin as a box sized by market cap and colored from red to green by the 24h price change.
#' @details The color limits are the 5th and 95th percentiles
#' of the changes, so a few outliers do not wash out the rest. Coins without
#' 24h change are labeled n/a and colored white.
#' @param listings the `data` of [get_listings()]
#' @inheritParams plot_timeseries
#' @return plotly object
#' @export
#' @examples
#' listings <- data.frame(
#'   name_symbol = c("Alpha (A)", "Beta (B)", "Gamma (C)"),
#'   USD_price = c(121, 25, 0.5),
#'   USD_volume_24h = c(1e9, 5e8, 1e6),
#'   USD_percent_change_24h = c(2.5, -4, 0.3),
#'   USD_percent_change_7d = c(10, -1, 3),
#'   USD_percent_change_30d = c(-5, 20, 0),
#'   USD_percent_change_60d = c(7, -12, 1),
#'   USD_percent_change_90d = c(30, -40, 2),
#'   USD_market_cap = c(2e12, 3e11, 1e9),
#'   USD_fully_diluted_market_cap = c(2.1e12, 3e11, 1e9)
#' )
#' plot_treemap(listings = listings)
plot_treemap <- function(listings, mode = "light") {
  top <- utils::head(listings, 100)
  market_cap <- top$USD_market_cap
  market_cap[is.na(market_cap)] <- 0
  change <- top$USD_percent_change_24h
  limit <- max(abs(stats::quantile(change, c(.05, .95), na.rm = TRUE)))
  # %{color} in a plotly template is the color string, so the label text is built here
  change_text <- ifelse(is.na(change), "n/a", sprintf("%.2f%%", change))
  change[is.na(change)] <- 0
  n <- nrow(top)
  result <- plotly::plot_ly(
    type = "treemap",
    ids = c("root", as.character(seq_len(n))),
    labels = c("Top 100", top$name_symbol),
    parents = c("", rep("root", n)),
    values = c(sum(market_cap), market_cap),
    branchvalues = "total",
    marker = list(
      colors = c(0, change),
      colorscale = colorscale_change,
      cmin = -limit,
      cmax = limit,
      showscale = TRUE
    ),
    text = c("", change_text),
    texttemplate = "%{label}<br>%{text}",
    # plotly picks label colors as if the page were white, which hides them in dark mode
    textfont = list(color = generate_text_color(mode = mode)),
    hovertemplate = "%{label}<br>Market cap: $%{value:,.0f}<br>24h: %{text}<extra></extra>"
  ) %>%
    plotly::layout(title = "Top 100 by market cap, colored by 24h change") %>%
    plot_theme(mode = mode)
  return(result)
}
##########################################################################################
# RETURNS CALENDAR
##########################################################################################
#' @title Plot the heat map of monthly returns by year
#' @description Plots the months of each year, colored from red to green by their return.
#' @details The color limit is the 95th percentile of the absolute returns, so a few extreme
#' months do not wash out the rest.
#' @param calendar matrix from [compute_monthly_returns()]
#' @param label label of the coin for the title, or `NULL` for none
#' @inheritParams plot_timeseries
#' @return plotly object
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:799,
#'   close = 100 * exp(cumsum(rnorm(800, mean = 0.001, sd = 0.02)))
#' )
#' plot_returns_calendar(
#'   calendar = compute_monthly_returns(history = prices),
#'   label = "Alpha (A)"
#' )
plot_returns_calendar <- function(calendar, label = NULL, mode = "light") {
  limit <- unname(stats::quantile(abs(calendar), .95, na.rm = TRUE))
  result <- plotly::plot_ly(
    x = colnames(calendar),
    y = rownames(calendar),
    z = calendar,
    type = "heatmap",
    zmin = -limit,
    zmax = limit,
    colorscale = colorscale_change,
    hovertemplate = "%{x} %{y}<br>%{z:.2f}%<extra></extra>"
  ) %>%
    plotly::layout(
      title = paste(c("Monthly returns", label), collapse = ": "),
      # the grid would show through the faint and the empty months
      xaxis = list(title = "", showgrid = FALSE),
      yaxis = list(title = "", type = "category", showgrid = FALSE)
    ) %>%
    plot_theme(mode = mode)
  return(result)
}
##########################################################################################
# VOLATILITY CHART
##########################################################################################
#' @title Plot the volatility of a coin
#' @description Plots three panels: the volatility over the whole history, the last days in standard deviations, and the forecast of the next days.
#' @details The upper panel is the volatility of every
#' `month_days`-day period over the whole history, annualized, with its
#' median and 95th percentile: where the line is now shows how rough the
#' last month was. With the log returns \eqn{r_t}, it is
#' \deqn{\sigma_t = 100 \cdot \sqrt{365} \cdot \mathrm{sd}(r_{t-m+1}, \dots, r_t)}
#' for \eqn{m} days. The middle panel shows each of the last `days` days as a bar
#' of its move in the standard deviations the GARCH model expected for it,
#' \eqn{z_t = e_t / \sigma_t}, with \eqn{e_t} the residual and \eqn{\sigma_t} the
#' model's standard deviation of the day, red for falls and green for rises, with lines at 2 and 4 standard
#' deviations. The lower panel shows the last `context_days` closes and the
#' forecast of the next days: the median close, and the ranges of the middle
#' half and of probability `level` (see [compute_volatility_analysis()]). Without a
#' GARCH model only the upper panel is drawn.
#' @param analysis the result of [compute_volatility_analysis()]
#' @param days days of the middle panel
#' @param context_days closes before the forecast in the lower panel
#' @inheritParams plot_timeseries
#' @return plotly object
#' @importFrom plotly plot_ly add_lines layout subplot
#' @importFrom stats quantile
#' @importFrom utils tail
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:999,
#'   close = 100 * exp(cumsum(rnorm(1000, mean = 0.001, sd = 0.02)))
#' )
#' plot_volatility(analysis = compute_volatility_analysis(history = prices))
plot_volatility <- function(analysis, mode = "light", days = 90, context_days = 30) {
  series <- analysis$series
  month <- analysis$settings$month_days
  volatility <- series[!is.na(series$volatility_month), ]
  level <- function(p, name, dash) {
    value <- stats::quantile(volatility$volatility_month, p)
    list(
      x = range(volatility$date), y = rep(value, 2), name = name,
      line = list(width = 1, dash = dash, color = average_colors[2]),
      hovertemplate = paste0(name, ": %{y:.1f}%<extra></extra>")
    )
  }
  upper <- plotly::plot_ly(
    x = volatility$date,
    y = round(volatility$volatility_month, 2),
    type = "scatter",
    mode = "lines",
    line = list(width = 1, color = "#ff7f0e"),
    name = paste0(month, "-day volatility"),
    hovertemplate = paste0("%{x}<br>", month, "-day volatility: %{y:.1f}% a year<extra></extra>")
  )
  for (line in list(level(0.5, "Median", "dash"), level(0.95, "95th percentile", "dot"))) {
    upper <- do.call(plotly::add_lines, c(list(upper, inherit = FALSE), line))
  }
  # the day in full on hover: with years in view plotly shows only the month
  upper <- plotly::layout(upper, yaxis = list(title = "% a year", ticksuffix = "%"), xaxis = list(title = "", hoverformat = "%Y-%m-%d"))
  title <- paste0(analysis$coin, ": volatility")
  if (is.null(analysis$garch)) {
    result <- plotly::layout(upper, title = list(text = title, x = 0.01, xanchor = "left"), legend = list(orientation = "h", x = 0.5, xanchor = "center")) %>%
      plot_theme(mode = mode) %>%
      compact_traces()
    return(result)
  }
  recent <- utils::tail(series[!is.na(series$garch_z), ], days)
  lower <- plotly::plot_ly(
    x = recent$date,
    y = recent$garch_z,
    type = "bar",
    marker = list(color = ifelse(recent$garch_z < 0, generate_change_colors(strength = 1, gain = FALSE), generate_change_colors(strength = 1, gain = TRUE))),
    customdata = recent$return_pct,
    name = "Daily move in GARCH standard deviations",
    hovertemplate = "%{x}<br>%{customdata:+.2f}%, %{y:+.1f} standard deviations<extra></extra>"
  )
  for (z in c(-4, -2, 2, 4)) {
    lower <- plotly::add_lines(lower,
      x = range(recent$date), y = c(z, z), inherit = FALSE, showlegend = FALSE, hoverinfo = "skip",
      line = list(width = 1, dash = if (abs(z) == 2) "dash" else "dot", color = generate_text_color(mode = mode))
    )
  }
  lower <- plotly::layout(lower, yaxis = list(title = paste("Last", days, "days, sd")), xaxis = list(title = ""))
  ahead <- plot_forecast(analysis = analysis, mode = mode, context_days = context_days)
  result <- plotly::subplot(upper, lower, ahead, nrows = 3, heights = c(0.38, 0.31, 0.31), titleY = TRUE, margin = 0.05) %>%
    plotly::layout(
      title = list(text = title, x = 0.01, xanchor = "left"),
      # below the dates of the lower panel, which plotly would otherwise draw it over
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      margin = list(b = 90),
      bargap = 0.2
    ) %>%
    plot_theme(mode = mode) %>%
    compact_traces()
  return(result)
}
##########################################################################################
# FORECAST CHART
##########################################################################################
#' @title Plot the forecast of a coin
#' @description Plots the last closes of a coin and the forecast of its next days from the GARCH model of [compute_volatility_analysis()].
#' @details The forecast is the median close, and the
#' ranges of the middle half and of probability `level`, which start from the
#' last close. Hover over the median line for the ranges of a day. It is the
#' lower panel of [plot_volatility()], on its own.
#' @param analysis the result of [compute_volatility_analysis()], with a forecast: there is none when the GARCH model could not be fitted
#' @param context_days closes before the forecast
#' @inheritParams plot_timeseries
#' @return plotly object
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:999,
#'   close = 100 * exp(cumsum(rnorm(1000, mean = 0.001, sd = 0.02)))
#' )
#' analysis <- compute_volatility_analysis(history = prices)
#' plot_forecast(analysis = analysis)
#' # the next 14 days after the last 60 closes
#' plot_forecast(
#'   analysis = compute_volatility_analysis(
#'     history = prices,
#'     forecast_days = 14
#'   ),
#'   context_days = 60
#' )
plot_forecast <- function(analysis, mode = "light", context_days = 30) {
  if (is.null(analysis$forecast)) {
    stop("The analysis has no forecast, as the GARCH model could not be fitted: see compute_volatility_analysis().", call. = FALSE)
  }
  level <- round(100 * analysis$settings$level)
  closes <- utils::tail(analysis$series, context_days)
  last <- utils::tail(closes, 1)
  # the ranges start from the last close
  columns <- c("low", "low_50", "median", "high_50", "high")
  start <- data.frame(date = last$date, matrix(last$close, 1, 5, dimnames = list(NULL, columns)))
  cone <- rbind(start, analysis$forecast$days[c("date", columns)])
  color <- average_colors[1]
  band <- function(alpha) sprintf("rgba(59,130,246,%s)", alpha)
  result <- plotly::plot_ly(
    x = closes$date,
    y = closes$close,
    type = "scatter",
    mode = "lines",
    line = list(width = 1.5, color = color),
    name = "Close",
    hovertemplate = "%{x}<br>Close: $%{y:,.6~g}<extra></extra>"
  ) %>%
    plotly::add_ribbons(
      x = cone$date, ymin = cone$low, ymax = cone$high, inherit = FALSE,
      name = paste0(level, "% range"), fillcolor = band(0.15), line = list(width = 0), hoverinfo = "skip"
    ) %>%
    plotly::add_ribbons(
      x = cone$date, ymin = cone$low_50, ymax = cone$high_50, inherit = FALSE,
      name = "50% range", fillcolor = band(0.3), line = list(width = 0), hoverinfo = "skip"
    ) %>%
    plotly::add_lines(
      x = cone$date, y = cone$median, inherit = FALSE, name = "Forecast median",
      line = list(width = 1.5, dash = "dash", color = color),
      customdata = lapply(seq_len(nrow(cone)), function(i) unname(unlist(cone[i, c("low", "low_50", "high_50", "high")]))),
      hovertemplate = paste0(
        "%{x}<br>Median: $%{y:,.6~g}<br>50%: $%{customdata[1]:,.6~g} to $%{customdata[2]:,.6~g}<br>",
        level, "%: $%{customdata[0]:,.6~g} to $%{customdata[3]:,.6~g}<extra></extra>"
      )
    ) %>%
    plotly::layout(
      yaxis = list(title = "Next days, USD"),
      xaxis = list(title = ""),
      # under the chart: beside it, the legend would take half the width of a phone
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      margin = list(b = 80)
    ) %>%
    plot_theme(mode = mode)
  return(result)
}
##########################################################################################
# DRAWDOWNS CHART
##########################################################################################
#' @title Plot the falls of a coin from its high
#' @description Plots the close on a log scale with the all-time high so far, and under it the drawdown over the whole history.
#' @details The lower panel is the
#' drawdown, how far each close is below that high (see [compute_drawdown()]), with
#' a dashed line at `min_depth` percent. The falls of the analysis are shaded
#' from their peak to their recovery, the current one in amber, and their
#' troughs carry their rank, as in [generate_drawdown_table()]; hover over a trough
#' for its dates.
#' @param analysis the result of [compute_drawdown_analysis()]
#' @inheritParams plot_timeseries
#' @return plotly object
#' @importFrom plotly plot_ly add_lines add_trace layout subplot
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:999,
#'   close = 100 * exp(cumsum(rnorm(1000, mean = 0.001, sd = 0.02)))
#' )
#' plot_drawdowns(analysis = compute_drawdown_analysis(history = prices))
plot_drawdowns <- function(analysis, mode = "light") {
  series <- analysis$series
  episodes <- analysis$episodes
  current <- "rgba(245,158,11,%s)"
  price <- plotly::plot_ly(
    x = series$date,
    y = series$close,
    type = "scatter",
    mode = "lines",
    line = list(width = 1, color = "#ff7f0e"),
    name = "close",
    hovertemplate = "%{x}<br>Close: $%{y:,.6~g}<extra></extra>"
  ) %>%
    plotly::add_lines(
      x = series$date,
      y = series$high,
      inherit = FALSE,
      line = list(width = 1, dash = "dot", color = generate_text_color(mode = mode)),
      name = "All-time high so far",
      hovertemplate = "%{x}<br>All-time high so far: $%{y:,.6~g}<extra></extra>"
    ) %>%
    plotly::layout(yaxis = list(title = "USD, log scale", type = "log"))
  under <- plotly::plot_ly(
    x = series$date,
    y = round(series$drawdown_pct, 2),
    type = "scatter",
    mode = "lines",
    fill = "tozeroy",
    line = list(width = 1, color = generate_change_colors(strength = 1, gain = FALSE)),
    fillcolor = generate_change_colors(strength = 0.2, gain = FALSE),
    name = "From high",
    hovertemplate = "%{x}<br>From high: %{y:.1f}%<extra></extra>"
  ) %>%
    plotly::add_lines(
      x = range(series$date), y = rep(-analysis$min_depth, 2), inherit = FALSE, showlegend = FALSE, hoverinfo = "skip",
      line = list(width = 1, dash = "dash", color = generate_text_color(mode = mode))
    )
  shapes <- list()
  if (nrow(episodes) > 0) {
    end <- ifelse(episodes$ongoing, as.character(analysis$last_date), as.character(episodes$recovery_date))
    back <- ifelse(
      episodes$ongoing,
      paste0("not back at the high yet, ", format_number(x = episodes$days_total, digits = 0), " days so far"),
      paste0("back at the high ", episodes$recovery_date, ", ", format_number(x = episodes$days_total, digits = 0), " days after the peak")
    )
    under <- plotly::add_trace(under,
      x = episodes$trough_date,
      y = episodes$depth_pct,
      type = "scatter",
      mode = "markers+text",
      inherit = FALSE,
      text = episodes$rank,
      textposition = "bottom center",
      textfont = list(color = generate_text_color(mode = mode), size = 11),
      marker = list(size = 7, color = ifelse(episodes$ongoing, sprintf(current, 1), generate_change_colors(strength = 1, gain = FALSE))),
      name = paste0("Falls of ", analysis$min_depth, "% or more"),
      customdata = paste0(
        "#", episodes$rank, ": ", sprintf("%.1f", episodes$depth_pct), "%<br>",
        "peak ", episodes$peak_date, ", trough ", episodes$trough_date, "<br>", back
      ),
      hovertemplate = "%{customdata}<extra></extra>"
    )
    shapes <- lapply(seq_len(nrow(episodes)), function(i) {
      list(
        type = "rect", xref = "x", yref = "paper", x0 = as.character(episodes$peak_date[i]), x1 = end[i], y0 = 0, y1 = 1,
        fillcolor = if (episodes$ongoing[i]) sprintf(current, 0.15) else generate_change_colors(strength = 0.12, gain = FALSE),
        line = list(width = 0), layer = "below"
      )
    })
  }
  under <- plotly::layout(under, yaxis = list(title = "From high", ticksuffix = "%"))
  chart <- plotly::subplot(price, under, nrows = 2, heights = c(0.55, 0.45), shareX = TRUE, titleY = TRUE, margin = 0.03)
  # set directly: layout() merges with modifyList(), which drops a list of shapes without names
  chart$x$layout$shapes <- shapes
  result <- chart %>%
    plotly::layout(
      title = list(text = paste0(analysis$coin, ": falls from the all-time high"), x = 0.01, xanchor = "left"),
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      margin = list(b = 60),
      # the day in full on hover: with years in view plotly shows only the month
      xaxis = list(title = "", hoverformat = "%Y-%m-%d")
    ) %>%
    plot_theme(mode = mode) %>%
    compact_traces()
  return(result)
}
##########################################################################################
# TABULATE THE FALLS OF A COIN
##########################################################################################
#' @title Tabulate the falls of a coin
#' @description Builds a sortable table of the falls of [compute_drawdown_analysis()], the deepest first, with the numbers of the chart of [plot_drawdowns()].
#' @details The fall is shaded red, more strongly the deeper it is, and the current fall,
#' which has not gotten back to its high, is in bold.
#' @param analysis the result of [compute_drawdown_analysis()]
#' @return DT datatable
#' @importFrom DT JS datatable formatCurrency formatStyle styleInterval styleEqual
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:999,
#'   close = 100 * exp(cumsum(rnorm(1000, mean = 0.001, sd = 0.02)))
#' )
#' generate_drawdown_table(
#'   analysis = compute_drawdown_analysis(history = prices)
#' )
generate_drawdown_table <- function(analysis) {
  episodes <- analysis$episodes
  table <- data.frame(
    episodes$rank, episodes$peak_date, episodes$peak_price, episodes$trough_date, episodes$trough_price,
    episodes$depth_pct, episodes$days_to_trough, episodes$recovery_date, episodes$days_to_recover, episodes$days_total,
    episodes$ongoing
  )
  names(table) <- c(
    "#", "Peak", "High", "Trough", "Low", "Fall", "Days to trough", "Back at high", "Days to recover", "Days in all", "ongoing"
  )
  # prices of a few dollars and of fractions of a cent in one column, as in the text of the cards
  price <- DT::JS(
    "function(data, type) {",
    "  if (type !== 'display' || data === null) return data;",
    "  var x = Number(data);",
    "  if (x >= 1000) return '$' + x.toLocaleString('en-US', {maximumFractionDigits: 0});",
    "  if (x >= 1) return '$' + x.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2});",
    "  return '$' + Number(x.toPrecision(4)).toLocaleString('en-US', {maximumSignificantDigits: 4});",
    "}"
  )
  # the dates and days a fall that goes on does not have yet
  missing <- function(text) DT::JS(sprintf("function(data, type) { return type === 'display' && data === null ? '%s' : data; }", text))
  days <- DT::JS(
    "function(data, type) {",
    "  if (type !== 'display') return data;",
    "  return data === null ? '\\u2013' : Number(data).toLocaleString('en-US');",
    "}"
  )
  result <- DT::datatable(table,
    rownames = FALSE,
    selection = "none",
    options = list(
      dom = if (nrow(table) > 20) "tp" else "t",
      pageLength = 20,
      columnDefs = list(
        list(targets = c(2, 4), render = price),
        list(targets = 7, render = missing("not yet")),
        list(targets = c(6, 8, 9), render = days),
        list(targets = 10, visible = FALSE),
        list(targets = c(0, 2, 4:6, 8:9), className = "dt-right")
      )
    )
  ) %>%
    DT::formatCurrency("Fall", currency = "%", before = FALSE, digits = 1) %>%
    DT::formatStyle("Fall", backgroundColor = DT::styleInterval(
      seq(-90, -10, by = 10), generate_change_colors(strength = seq(1, 0.1, length.out = 10), gain = FALSE)
    )) %>%
    DT::formatStyle(names(table), valueColumns = "ongoing", fontWeight = DT::styleEqual(TRUE, "bold"))
  return(result)
}
##########################################################################################
# SEASONALITY CHART
##########################################################################################
#' @title Plot the seasonality of a coin
#' @description Plots two panels with a bar per group of [compute_seasonality_analysis()]: the mean return and the share of returns above 0.
#' @details The upper panel shows the mean return, green above 0 and red below, with the
#' median as a diamond; the lower one shows the share of the returns above 0,
#' with a dashed line at 50%. Hover over a bar for all the numbers of its
#' group.
#' @param analysis the result of [compute_seasonality_analysis()]
#' @inheritParams plot_timeseries
#' @return plotly object
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:799,
#'   close = 100 * exp(cumsum(rnorm(800, mean = 0.001, sd = 0.02)))
#' )
#' analysis <- compute_seasonality_analysis(history = prices, period = "month")
#' plot_seasonality(analysis = analysis)
#' plot_seasonality(
#'   analysis = compute_seasonality_analysis(history = prices, period = "day"),
#'   mode = "dark"
#' )
plot_seasonality <- function(analysis, mode = "light") {
  groups <- analysis$groups
  words <- seasonality_periods[[analysis$period]]
  digits <- compute_return_digits(period = analysis$period)
  # plotly reads week numbers as numbers, so the groups are text on a category axis
  x <- as.character(groups$group)
  number <- function(value) sprintf(paste0("%+.", digits, "f%%"), value)
  hover <- paste0(
    words$group, ": ", x, "<br>",
    "Mean: ", number(groups$mean_pct), "<br>",
    "Median: ", number(groups$median_pct), "<br>",
    "Up: ", round(groups$up_pct * groups$returns / 100), " of ", groups$returns, " (", sprintf("%.0f", groups$up_pct), "%)<br>",
    "Best: ", number(groups$best_pct), ", worst: ", number(groups$worst_pct)
  )
  returns <- plotly::plot_ly(
    x = x,
    y = groups$mean_pct,
    type = "bar",
    marker = list(color = ifelse(groups$mean_pct >= 0, generate_change_colors(strength = 1, gain = TRUE), generate_change_colors(strength = 1, gain = FALSE))),
    name = "Mean",
    customdata = hover,
    hovertemplate = "%{customdata}<extra></extra>"
  ) %>%
    plotly::add_trace(
      x = x,
      y = groups$median_pct,
      type = "scatter",
      mode = "markers",
      inherit = FALSE,
      marker = list(symbol = "diamond", size = 8, color = generate_text_color(mode = mode)),
      name = "Median",
      customdata = hover,
      hovertemplate = "%{customdata}<extra></extra>"
    ) %>%
    plotly::layout(yaxis = list(title = "Return", ticksuffix = "%"))
  up <- plotly::plot_ly(
    x = x,
    y = groups$up_pct,
    type = "bar",
    marker = list(color = ifelse(groups$up_pct >= 50, generate_change_colors(strength = 0.5, gain = TRUE), generate_change_colors(strength = 0.5, gain = FALSE))),
    name = "Share up",
    customdata = hover,
    hovertemplate = "%{customdata}<extra></extra>"
  ) %>%
    plotly::layout(yaxis = list(title = "Up", ticksuffix = "%", range = c(0, 100)))
  chart <- plotly::subplot(returns, up, nrows = 2, heights = c(0.6, 0.4), shareX = TRUE, titleY = TRUE, margin = 0.03)
  # set directly: layout() merges with modifyList(), which drops a list of shapes without names
  chart$x$layout$shapes <- list(list(
    type = "line", xref = "paper", x0 = 0, x1 = 1, yref = "y2", y0 = 50, y1 = 50,
    line = list(width = 1, dash = "dash", color = generate_text_color(mode = mode))
  ))
  result <- chart %>%
    plotly::layout(
      title = list(text = paste0(analysis$coin, ": ", words$title), x = 0.01, xanchor = "left"),
      legend = list(orientation = "h", x = 0.5, xanchor = "center", y = 0, yanchor = "bottom", yref = "container"),
      margin = list(b = 60),
      xaxis = list(title = "", type = "category", categoryorder = "array", categoryarray = x)
    ) %>%
    plot_theme(mode = mode)
  return(result)
}
##########################################################################################
# TABULATE THE SEASONALITY OF A COIN
##########################################################################################
#' @title Tabulate the seasonality of a coin
#' @description Builds a table with a row per group of [compute_seasonality_analysis()], in their natural order, with the numbers of the chart of [plot_seasonality()].
#' @details The mean and the median are shaded red below 0 and
#' green above it, and the share up red below 50% and green above it, more
#' strongly the further they are from the middle.
#' @param analysis the result of [compute_seasonality_analysis()]
#' @return DT datatable
#' @importFrom DT styleInterval datatable formatCurrency formatStyle
#' @export
#' @examples
#' set.seed(1)
#' prices <- data.frame(
#'   name = "Alpha",
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:799,
#'   close = 100 * exp(cumsum(rnorm(800, mean = 0.001, sd = 0.02)))
#' )
#' generate_seasonality_table(
#'   analysis = compute_seasonality_analysis(history = prices, period = "month")
#' )
generate_seasonality_table <- function(analysis) {
  groups <- analysis$groups
  digits <- compute_return_digits(period = analysis$period)
  # week numbers sort as numbers when a header is clicked
  group <- if (analysis$period == "week") as.integer(as.character(groups$group)) else as.character(groups$group)
  table <- data.frame(group, groups$returns, groups$mean_pct, groups$median_pct, groups$up_pct, groups$best_pct, groups$worst_pct)
  names(table) <- c(seasonality_periods[[analysis$period]]$group, "Returns", "Mean", "Median", "Up", "Best", "Worst")
  # 5 shades on each side of the middle, up to the largest distance from it
  shade <- function(values, middle) {
    limit <- max(abs(values - middle), 1e-9)
    steps <- c(1, 0.8, 0.6, 0.4, 0.2)
    DT::styleInterval(
      middle + limit * seq(-0.9, 0.9, by = 0.2),
      c(generate_change_colors(strength = steps, gain = FALSE), generate_change_colors(strength = 0, gain = TRUE), generate_change_colors(strength = rev(steps), gain = TRUE))
    )
  }
  result <- DT::datatable(table,
    rownames = FALSE,
    selection = "none",
    options = list(
      dom = "t",
      pageLength = nrow(table),
      # the natural order of the groups, not the alphabetical one
      order = list(),
      columnDefs = list(list(targets = 1:6, className = "dt-right"))
    )
  ) %>%
    DT::formatCurrency(c("Mean", "Median", "Best", "Worst"), currency = "%", before = FALSE, digits = digits) %>%
    DT::formatCurrency("Up", currency = "%", before = FALSE, digits = 0) %>%
    DT::formatStyle(c("Mean", "Median"), backgroundColor = shade(c(groups$mean_pct, groups$median_pct), 0)) %>%
    DT::formatStyle("Up", backgroundColor = shade(groups$up_pct, 50))
  return(result)
}
##########################################################################################
# TABULATE THE MARKET LISTINGS
##########################################################################################
#' @title Tabulate the market listings
#' @description Builds a sortable table of the market listings with 100 rows per page, the price in dollars and the price changes in percent.
#' @details Numbers are rounded to 2 decimals. Losses are shaded red and gains green, more strongly the larger the
#' change, in steps of 0.1 percentile from the 5th to the 95th. Changes near
#' zero keep the table's own background, so the table suits the light and the
#' dark mode.
#' @param listings the `data` of [get_listings()]
#' @return DT datatable
#' @importFrom stats quantile
#' @importFrom DT JS datatable formatStyle styleInterval formatCurrency
#' @export
#' @examples
#' listings <- data.frame(
#'   name_symbol = c("Alpha (A)", "Beta (B)", "Gamma (C)"),
#'   USD_price = c(121, 25, 0.5),
#'   USD_volume_24h = c(1e9, 5e8, 1e6),
#'   USD_percent_change_24h = c(2.5, -4, 0.3),
#'   USD_percent_change_7d = c(10, -1, 3),
#'   USD_percent_change_30d = c(-5, 20, 0),
#'   USD_percent_change_60d = c(7, -12, 1),
#'   USD_percent_change_90d = c(30, -40, 2),
#'   USD_market_cap = c(2e12, 3e11, 1e9),
#'   USD_fully_diluted_market_cap = c(2.1e12, 3e11, 1e9)
#' )
#' generate_listings_table(listings = listings)
generate_listings_table <- function(listings) {
  names(listings) <- gsub("USD_|percent_", "", names(listings))
  listings <- data.frame(listings, check.names = FALSE)
  numeric_columns <- vapply(listings, is.numeric, logical(1))
  listings[numeric_columns] <- round(listings[numeric_columns], 2)

  change_columns <- c("change_24h", "change_7d", "change_30d", "change_60d", "change_90d")
  breaks <- stats::quantile(unlist(listings[change_columns]), probs = seq(.05, .95, .001), na.rm = TRUE)
  colors <- c(
    generate_change_colors(strength = seq(1, 0, length.out = sum(breaks < 0)), gain = FALSE),
    generate_change_colors(strength = seq(0, 1, length.out = sum(breaks >= 0) + 1), gain = TRUE)
  )

  # volumes and market caps as $1.30T, $31.52B, $718.19M; sorting and search keep the full number
  dollars <- DT::JS(
    "function(data, type) {",
    "  if (type !== 'display' || data === null) return data;",
    "  var x = Number(data), units = [[1e12, 'T'], [1e9, 'B'], [1e6, 'M'], [1e3, 'K']];",
    "  for (var i = 0; i < units.length; i++) {",
    "    if (Math.abs(x) >= units[i][0]) return '$' + (x / units[i][0]).toFixed(2) + units[i][1];",
    "  }",
    "  return '$' + x.toFixed(2);",
    "}"
  )
  # DT counts the columns from 0, and the row names are column 0
  big_columns <- match(c("volume_24h", "market_cap", "fully_diluted_market_cap"), names(listings))

  result <- DT::datatable(listings, options = list(
    stateSave = TRUE,
    pageLength = 100,
    lengthMenu = list(c(20, 50, 100, -1), c("20", "50", "100", "All")),
    columnDefs = list(list(targets = big_columns, render = dollars, className = "dt-right"))
  )) %>%
    DT::formatStyle(change_columns, backgroundColor = DT::styleInterval(breaks, colors)) %>%
    DT::formatCurrency("price", currency = "$", digits = 4) %>%
    DT::formatCurrency(change_columns, currency = "%", before = FALSE, digits = 2)
  return(result)
}
