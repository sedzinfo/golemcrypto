##########################################################################################
# NORMALIZED PRICES
##########################################################################################
#' @title Normalize close prices to 100
#' @description Divides the close of each coin by its first close on or after the date by which all
#'   of them have started, times 100.
#' @details Every coin starts at 100 on its first close in that period, so their lines can be
#'   compared directly: 150 means the price rose by half since then. With \eqn{P_{c,t}} the
#'   close of coin \eqn{c} on day \eqn{t}, the index is
#'   \deqn{I_{c,t} = 100 \cdot \frac{P_{c,t}}{P_{c,t_c}}, \quad t \ge t_c = \min \{ t \ge t_0 : P_{c,t} \text{ exists} \}, \quad t_0 = \max_c \min \{ t : P_{c,t} \text{ exists} \}}
#'   where \eqn{t_0} is the date by which all coins have started, and \eqn{t_c} the first day of
#'   coin \eqn{c} from then on: later than \eqn{t_0} when coin \eqn{c} has no close on \eqn{t_0}.
#' @param history price history from [get_history()], with `name_symbol`, `timestamp` and
#'   `close` columns, sorted by coin and date
#' @return `history` from the first common date on, with an `index` column
#' @export
#' @examples
#' history <- data.frame(
#'   name_symbol = rep(c("Alpha (A)", "Beta (B)"), each = 3),
#'   timestamp = rep(as.Date("2024-01-01") + 0:2, 2),
#'   close = c(10, 11, 12, 200, 180, 220)
#' )
#' compute_normalized_prices(history = history)
compute_normalized_prices <- function(history) {
  first_date <- as.Date(
    max(tapply(as.numeric(history$timestamp), history$name_symbol, min)),
    origin = "1970-01-01"
  )
  prices <- history[history$timestamp >= first_date, ]
  prices$index <- stats::ave(prices$close, prices$name_symbol, FUN = function(x) x / x[1] * 100)
  return(prices)
}
##########################################################################################
# RELATIVE PRICES
##########################################################################################
#' @title Compute normalized prices relative to one of the coins
#' @description Computes the relative strength of each coin against a base coin: the ratio of
#'   their normalized prices, so 100 on the first common date, as in [compute_normalized_prices()].
#' @details A line that rises did better than the base, one that falls did worse, and 120
#'   means 20% better since the start: Ethereum against Bitcoin is the ETH/BTC ratio,
#'   normalized to 100. With \eqn{I_{c,t}} the normalized price of coin \eqn{c} and
#'   \eqn{I_{b,s(t)}} that of the base coin on day \eqn{s(t)}, the last day on or before
#'   \eqn{t} on which the base has a close, the relative price is
#'   \deqn{R_{c,t} = 100 \cdot \frac{I_{c,t}}{I_{b,s(t)}}}
#'   so on a day the base has no close, its last close before stands in.
#' @param prices prices from [compute_normalized_prices()]
#' @param base the `name_symbol` of the coin to divide by, one of those of `prices`
#' @return the rows of `prices` of the other coins, with `index` the ratio to the base times
#'   100, the base's own `index` in `base_index`, and `base`
#' @export
#' @examples
#' history <- data.frame(
#'   name_symbol = rep(c("Alpha (A)", "Beta (B)"), each = 3),
#'   timestamp = rep(as.Date("2024-01-01") + 0:2, 2),
#'   close = c(10, 11, 12, 200, 180, 220)
#' )
#' compute_relative_prices(
#'   prices = compute_normalized_prices(history = history),
#'   base = "Beta (B)"
#' )
compute_relative_prices <- function(prices, base) {
  if (!base %in% prices$name_symbol) stop("base must be one of the coins of prices", call. = FALSE)
  base_prices <- prices[prices$name_symbol == base, ]
  base_prices <- base_prices[order(base_prices$timestamp), ]
  others <- prices[prices$name_symbol != base, ]
  # the base's last close on or before each day
  at <- findInterval(as.numeric(others$timestamp), as.numeric(base_prices$timestamp))
  others <- others[at > 0, ]
  base_index <- base_prices$index[at[at > 0]]
  others$base_index <- base_index
  others$index <- others$index / base_index * 100
  others$base <- rep(base, nrow(others))
  rownames(others) <- NULL
  return(others)
}
##########################################################################################
# COMPUTE MONTHLY RETURNS OF A COIN
##########################################################################################
#' @title Compute monthly returns of a coin
#' @description Computes each month's return as its last close relative to the last close of
#'   the month before, in percent.
#' @details The first month, and the months still to come, are `NA`. With \eqn{C_m} the last
#'   close of month \eqn{m}, the return is
#'   \deqn{r_m = 100 \cdot \left( \frac{C_m}{C_{m-1}} - 1 \right)}
#' @param history price history of one coin from [get_history()], with `timestamp` and
#'   `close` columns, sorted by date
#' @return year by month matrix of returns in percent, rounded to 2 decimals, with the years
#'   as row names and `month.abb` as column names
#' @importFrom utils head
#' @export
#' @examples
#' history <- data.frame(
#'   timestamp = as.Date(c("2024-01-31", "2024-02-29", "2024-03-31")),
#'   close = c(100, 110, 121)
#' )
#' compute_monthly_returns(history = history)
compute_monthly_returns <- function(history) {
  check_one(history = history)
  month_close <- tapply(history$close, format(history$timestamp, "%Y-%m"), function(x) x[length(x)])
  month_return <- round((month_close / c(NA, utils::head(month_close, -1)) - 1) * 100, 2)
  months <- names(month_close)
  calendar <- tapply(
    month_return,
    list(substr(months, 1, 4), factor(as.integer(substr(months, 6, 7)), levels = 1:12)),
    sum
  )
  colnames(calendar) <- month.abb
  return(calendar)
}
##########################################################################################
# MOVING AVERAGE
##########################################################################################
#' @title Compute the moving average of prices
#' @description Computes the simple moving average: each day's value is the mean of the last
#'   `days` closes, that day included.
#' @details The first `days - 1` days have none. With \eqn{P_t} the close on day \eqn{t} and
#'   \eqn{n} the number of days,
#'   \deqn{\mathrm{SMA}_t = \frac{1}{n} \sum_{i=0}^{n-1} P_{t-i}}
#' @param close numeric vector of close prices, sorted by date
#' @param days number of days to average, such as 50 or 200
#' @return numeric vector as long as `close`, `NA` for the first `days - 1` days, and all
#'   `NA` when there are fewer than `days` closes, as for a coin younger than the average
#' @export
#' @examples
#' compute_moving_average(close = c(1, 2, 3, 4, 5), days = 3)
compute_moving_average <- function(close, days) {
  if (days > length(close)) {
    return(rep(NA_real_, length(close)))
  }
  result <- as.numeric(stats::filter(close, rep(1 / days, days), sides = 1))
  return(result)
}
##########################################################################################
# BOLLINGER BANDS
##########################################################################################
#' @title Compute Bollinger bands of prices
#' @description Computes John Bollinger's bands: the moving average of the last `days` closes
#'   (see [compute_moving_average()]), and `width` standard deviations of those closes above and
#'   below it.
#' @details The bands widen when the coin swings and narrow when it is calm; a close outside
#'   them is far from its recent level. The standard deviation is that of the closes in the
#'   window, divided by `days` and not `days - 1`, as Bollinger defined it. With
#'   \eqn{\mathrm{SMA}_t} the moving average of \eqn{n} days and \eqn{k} the `width`,
#'   \deqn{\sigma_t = \sqrt{\frac{1}{n} \sum_{i=0}^{n-1} \left( P_{t-i} - \mathrm{SMA}_t \right)^2}}
#'   \deqn{\mathrm{upper}_t = \mathrm{SMA}_t + k \sigma_t, \quad \mathrm{lower}_t = \mathrm{SMA}_t - k \sigma_t}
#' @param close numeric vector of close prices, sorted by date
#' @param days number of days of the average, 20 by default
#' @param width number of standard deviations from the average to the bands, 2 by default
#' @return data frame as long as `close` with `middle`, `upper` and `lower`, `NA` for the
#'   first `days - 1` days
#' @export
#' @examples
#' compute_bollinger_bands(close = c(10, 11, 12, 11, 10, 12, 14), days = 3)
compute_bollinger_bands <- function(close, days = 20, width = 2) {
  middle <- compute_moving_average(close = close, days = days)
  n <- length(close)
  variance <- rep(NA_real_, n)
  if (n >= days) {
    # the closes of each window, a row per day: the squared distances from the window's own
    # average, which the mean of the squares less the square of the mean would lose in rounding
    windows <- stats::embed(close, days)
    variance[days:n] <- rowMeans((windows - middle[days:n])^2)
  }
  spread <- width * sqrt(variance)
  result <- data.frame(middle = middle, upper = middle + spread, lower = middle - spread)
  return(result)
}
##########################################################################################
# RELATIVE STRENGTH INDEX
##########################################################################################
#' @title Compute the relative strength index of prices
#' @description Computes J. Welles Wilder's RSI, from 0 to 100: the share of the average daily
#'   rise in the average daily move.
#' @details The first averages are the means of the rises and the falls of the first `days`
#'   days; after that each day counts for `1 / days` of the average and the day before for
#'   the rest, as Wilder smoothed them. Traders read above 70 as overbought, a run up that
#'   may pause, and below 30 as oversold. With the rise
#'   \eqn{u_t = \max(P_t - P_{t-1}, 0)} and the fall \eqn{d_t = \max(P_{t-1} - P_t, 0)}, and
#'   \eqn{U_t} and \eqn{D_t} their smoothed averages over \eqn{n} days, so that
#'   \eqn{U_t = \frac{(n - 1) U_{t-1} + u_t}{n}} and the same for \eqn{D_t},
#'   \deqn{\mathrm{RSI}_t = 100 - \frac{100}{1 + U_t / D_t}}
#' @param close numeric vector of close prices, sorted by date
#' @param days number of days of the averages, 14 by default
#' @return numeric vector as long as `close`, `NA` for the first `days` days, 100 when the
#'   coin only rose and 50 when it did not move
#' @export
#' @examples
#' compute_rsi(close = c(100, 101, 102, 101, 103, 104, 103, 105), days = 3)
compute_rsi <- function(close, days = 14) {
  n <- length(close)
  out <- rep(NA_real_, n)
  if (n <= days) {
    return(out)
  }
  change <- diff(close)
  rise <- pmax(change, 0)
  fall <- pmax(-change, 0)
  smooth <- function(x) {
    first <- mean(x[seq_len(days)])
    rest <- x[-seq_len(days)]
    if (length(rest) == 0) {
      return(first)
    }
    result <- c(first, as.numeric(stats::filter(rest / days, (days - 1) / days, method = "recursive", init = first)))
    return(result)
  }
  up <- smooth(rise)
  down <- smooth(fall)
  value <- ifelse(down == 0, ifelse(up == 0, 50, 100), 100 - 100 / (1 + up / down))
  out[(days + 1):n] <- value
  return(out)
}
##########################################################################################
# DRAWDOWN
##########################################################################################
#' @title Compute the drawdown of prices
#' @description Computes how far each close is below the highest close up to that day, the
#'   all-time high so far, in percent.
#' @details The value is 0 on a new high and -50 at half of it:
#'   \deqn{D_t = 100 \cdot \left( \frac{P_t}{\max_{s \le t} P_s} - 1 \right)}
#' @param close numeric vector of close prices, sorted by date
#' @return numeric vector as long as `close`, from -100 to 0
#' @export
#' @examples
#' compute_drawdown(close = c(100, 120, 90, 130, 65))
compute_drawdown <- function(close) {
  result <- (close / cummax(close) - 1) * 100
  return(result)
}
