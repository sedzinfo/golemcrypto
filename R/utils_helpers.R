##########################################################################################
# COLORS OF PRICE CHANGES
##########################################################################################
#' @title Generate the colors of price changes
#' @description Generates the colors of price changes: losses are red and gains green, more
#'   opaque the larger the change, so that changes near zero take the color of the page in
#'   light and dark mode.
#' @details The colors are at most 75% opaque, so the text on top stays readable in both
#'   modes.
#' @param strength numbers from 0, no change, to 1, the largest change
#' @param gain `TRUE` for gains, `FALSE` for losses
#' @return CSS `rgba()` colors, one per `strength`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_change_colors(strength = c(0, 0.5, 1), gain = TRUE)
generate_change_colors <- function(strength, gain) {
  rgb <- if (gain) "25,135,84" else "220,53,69"
  result <- sprintf("rgba(%s,%.3f)", rgb, 0.75 * strength)
  return(result)
}
##########################################################################################
# COLOR SCALE OF PRICE CHANGES
##########################################################################################
#' @title Set the color scale for price changes
#' @description Sets the plotly version of `generate_change_colors()`: losses below the middle, gains
#'   above it and no color in the middle.
#' @noRd
#' @examples
#' \dontrun{
#' colorscale_change
#' }
colorscale_change <- list(
  c(0, generate_change_colors(strength = 1, gain = FALSE)),
  c(0.5, generate_change_colors(strength = 0, gain = FALSE)),
  c(0.5, generate_change_colors(strength = 0, gain = TRUE)),
  c(1, generate_change_colors(strength = 1, gain = TRUE))
)
##########################################################################################
# TEXT COLOR
##########################################################################################
#' @title Generate the text color of the light or dark mode
#' @description Generates the body text color of Bootstrap in the light or dark mode.
#' @param mode `"light"` or `"dark"`, the mode of the app
#' @return CSS color, the body text color of Bootstrap in that mode
#' @keywords internal
#' @examples
#' golemcrypto:::generate_text_color(mode = "dark")
generate_text_color <- function(mode) {
  result <- if (identical(mode, "dark")) "#dee2e6" else "#212529"
  return(result)
}
##########################################################################################
# PLOT THEME
##########################################################################################
#' @title Match a plotly chart to the light or dark mode
#' @description Makes the backgrounds of a plotly chart transparent and switches the colors of
#'   its text, grid and toolbar to suit the mode of the app.
#' @details plotly ignores the Bootstrap theme, so this is done on every axis of a chart with
#'   several panels.
#' @param p plotly object
#' @param mode `"light"` or `"dark"`, the value of the dark mode toggle
#' @return the plotly object `p`, with its layout changed
#' @importFrom plotly layout
#' @importFrom stats setNames
#' @keywords internal
#' @examples
#' p <- plotly::plot_ly(
#'   x = 1:3,
#'   y = c(2, 1, 3),
#'   type = "scatter",
#'   mode = "lines"
#' )
#' golemcrypto:::plot_theme(p = p, mode = "dark")
plot_theme <- function(p, mode) {
  grid <- list(gridcolor = if (identical(mode, "dark")) "rgba(255,255,255,0.1)" else "rgba(0,0,0,0.1)")
  # a chart made with subplot() has an axis per panel: yaxis2, yaxis3, ...
  axes <- union(c("xaxis", "yaxis"), grep("^[xy]axis[0-9]*$", names(p$x$layout), value = TRUE))
  # white or dark, and transparent: plotly colors its toolbar, which a phone always shows, after the
  # background, and a transparent black gives a half-black box
  background <- if (identical(mode, "dark")) "rgba(30,30,30,0)" else "rgba(255,255,255,0)"
  result <- do.call(plotly::layout, c(
    list(p,
      paper_bgcolor = background,
      plot_bgcolor = background,
      font = list(color = generate_text_color(mode = mode))
    ),
    stats::setNames(rep(list(grid), length(axes)), axes)
  ))
  return(result)
}
##########################################################################################
# PLOTLY SIZE
##########################################################################################
#' @title Shrink a long plotly chart for the browser
#' @description Builds a plotly chart and drops the repeated hover text and the second copy of
#' its data.
#' @details plotly repeats a hover template or text that is the same for every point once per
#' point, and keeps the attributes the chart was built from, a second copy of its data. For the
#' history of Bitcoin since 2013 that adds megabytes to the page and seconds to the drawing. The
#' chart is built, each such hover attribute keeps its one value once, and the second copy is
#' dropped.
#' @param p plotly object
#' @return the built plotly object
#' @keywords internal
#' @examples
#' chart <- plotly::plot_ly(
#'   x = 1:3,
#'   y = 1:3,
#'   type = "scatter",
#'   mode = "lines",
#'   hovertemplate = "%{y}"
#' )
#' golemcrypto:::compact_traces(p = chart)$x$data[[1]]$hovertemplate
compact_traces <- function(p) {
  built <- plotly::plotly_build(p)
  built$x$data <- lapply(built$x$data, function(trace) {
    for (name in c("hovertemplate", "text", "hovertext")) {
      value <- trace[[name]]
      if (length(value) > 1 && length(unique(value)) == 1) trace[[name]] <- value[[1]]
    }
    return(trace)
  })
  # the attributes the traces were built from, a second copy of all the data
  built$x$attrs <- NULL
  return(built)
}
##########################################################################################
# BUTTON COLORS
##########################################################################################
#' @title Generate the button colors of the light or dark mode
#' @description Generates the background colors of plotly buttons for the light or dark mode.
#' @details plotly buttons default to a light background, which hides the light text of the
#'   dark mode.
#' @param mode `"light"` or `"dark"`, the mode of the app
#' @return list with the `bgcolor` and `activecolor` of the buttons, as used by a plotly
#'   `rangeselector`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_button_colors(mode = "dark")
generate_button_colors <- function(mode) {
  if (identical(mode, "dark")) {
    result <- list(bgcolor = "#343a40", activecolor = "#6c757d")
  } else {
    result <- list(bgcolor = "#eeeeee", activecolor = "#d4d4d4")
  }
  return(result)
}
##########################################################################################
# GENERATE THE TITLE OF A CHART
##########################################################################################
#' @title Generate the title of a chart
#' @description Generates the title of a plotly chart, in the middle of the chart and under
#' plotly's toolbar.
#' @details Phones and tablets always show the toolbar, so the title has a row of its own under
#' it. The distance to the top is in pixels, so the titles of all the charts are at the same
#' height. A chart needs a top margin of 60 pixels for a title of one line, and of 20 more for
#' each further line.
#' @param text text of the title, in which `<br>` starts a new line
#' @return list for the `title` of [plotly::layout()]
#' @noRd
#' @examples
#' golemcrypto:::generate_chart_title(text = "Bitcoin (BTC): volatility")
generate_chart_title <- function(text) {
  # plotly draws a title of several lines 12 pixels higher
  top <- if (any(grepl("<br>", text, fixed = TRUE))) 44 else 32
  # plotly puts a title without an x in the middle
  result <- list(text = text, y = 1, yanchor = "top", yref = "container", pad = list(t = top))
  return(result)
}
##########################################################################################
# STOP WHEN A PRICE HISTORY HOLDS MORE THAN ONE COIN
##########################################################################################
#' @title Stop when a price history holds more than one coin
#' @description Stops with a clear error when a price history holds several coins, for the
#'   functions that work on one coin at a time, instead of giving a wrong result.
#' @param history price history from [get_history()]
#' @return `history`, invisibly, when it holds at most one coin
#' @keywords internal
#' @examples
#' history <- data.frame(name_symbol = c("Alpha (A)", "Beta (B)"))
#' try(golemcrypto:::check_one(history = history))
check_one <- function(history) {
  coins <- unique(history$name_symbol)
  if (length(coins) > 1) {
    stop(
      "history holds ", length(coins), " coins, keep one of them first, for example ",
      "history[history$name_symbol == \"", coins[1], "\", ]",
      call. = FALSE
    )
  }
  return(invisible(history))
}
##########################################################################################
# MINUTES SINCE
##########################################################################################
#' @title Compute the minutes since a time
#' @description Computes the number of minutes from a time until now.
#' @param time POSIXct time
#' @return number of minutes from `time` until now
#' @keywords internal
#' @examples
#' golemcrypto:::compute_minutes_since(time = Sys.time() - 90)
compute_minutes_since <- function(time) {
  result <- as.numeric(difftime(Sys.time(), time, units = "mins"))
  return(result)
}
##########################################################################################
# BUILD THE TEXT WITH THE SOURCE AND TIME OF THE MARKET LISTINGS
##########################################################################################
#' @title Build the text with the source and time of the market listings
#' @description Builds a text such as "Data: CoinMarketCap, updated 14:32", followed by the
#'   problem of the last download, if there was one.
#' @param time POSIXct time when the listings were downloaded, `NULL` when no download has
#'   worked yet
#' @param problem why the last download failed, from [get_listings()], or `NULL` when it
#'   worked
#' @return character string such as "Data: CoinMarketCap, updated 14:32", followed by
#'   `problem`, or `NULL` when there is no `time`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_updated_text(time = Sys.time())
#' golemcrypto:::generate_updated_text(
#'   time = Sys.time(),
#'   problem = "The market data cannot be downloaded right now."
#' )
generate_updated_text <- function(time, problem = NULL) {
  if (is.null(time)) {
    return(NULL)
  }
  result <- paste0("Data: CoinMarketCap, updated ", format(time, "%H:%M"), if (!is.null(problem)) paste(".", problem))
  return(result)
}
##########################################################################################
# SUMMARY CARD
##########################################################################################
#' @title Build one card of a summary in words
#' @description Builds a card of the Volatility and Drawdowns tabs: a headline and a list of
#'   sentences.
#' @param part list with a `headline` and `points`, as in the results of [generate_volatility_text()]
#'   and [generate_drawdown_text()]
#' @return `bslib::card()`
#' @keywords internal
#' @examples
#' golemcrypto:::summary_card(part = list(
#'   headline = "Last 2 days: +1.0% together, a normal rise",
#'   points = c("Day by day: 4 Nov +0.4%, 5 Nov +0.6%.", "...")
#' ))
summary_card <- function(part) {
  result <- bslib::card(
    bslib::card_header(tags$strong(part$headline)),
    bslib::card_body(tags$ul(class = "mb-0", lapply(part$points, tags$li)))
  )
  return(result)
}
