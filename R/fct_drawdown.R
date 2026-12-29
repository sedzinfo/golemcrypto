##########################################################################################
# DRAWDOWN EPISODES
##########################################################################################
#' @title Split a price history into falls
#' @description Splits a price history into its falls from the all-time high, the drawdown
#'   episodes.
#' @details A fall starts on the last close at an all-time high, the peak, goes down to its
#'   lowest close, the trough, and ends on the first close back at or above the peak. The last
#'   fall is still going on when the price has not gotten back to its high. The highs are those of
#'   the history given: for a coin whose history starts after its real all-time high, the first
#'   fall starts on the first day.
#'
#'   With the peak price \eqn{P_{peak}} and the trough price \eqn{P_{trough}}, the depth of a
#'   fall in percent is
#'   \deqn{depth = \left(\frac{P_{trough}}{P_{peak}} - 1\right) \times 100}
#'   and, with the dates of the peak, the trough and the recovery,
#'   \deqn{days\_to\_trough = d_{trough} - d_{peak}, \quad
#'   days\_to\_recover = d_{recovery} - d_{trough}, \quad
#'   days\_total = d_{recovery} - d_{peak}}
#'   where \eqn{d_{recovery}} is the last date while the fall goes on.
#' @param close numeric vector of close prices, sorted by date
#' @param date dates of the closes
#' @param min_depth smallest fall to keep, in percent below the peak: 20 keeps the falls that
#'   went at least 20% down, and the default, 0, keeps them all
#' @return data frame with a row per fall, the deepest first:
#'   `peak_date` and `peak_price`, `trough_date` and `trough_price`,
#'   `depth_pct` (from -100 to 0), `days_to_trough` (from the peak),
#'   `recovery_date` (`NA` while the fall goes on), `days_to_recover` (from
#'   the trough), `days_total` (from the peak to the recovery, or to the last
#'   date while the fall goes on) and `ongoing`
#' @export
#' @examples
#' compute_drawdown_episodes(
#'   close = c(100, 120, 90, 130, 65, 70),
#'   date = as.Date("2026-01-01") + 0:5
#' )
#' # only the falls of at least 40%
#' compute_drawdown_episodes(
#'   close = c(100, 120, 90, 130, 65, 70), date = as.Date("2026-01-01") + 0:5,
#'   min_depth = 40
#' )
compute_drawdown_episodes <- function(close, date, min_depth = 0) {
  n <- length(close)
  date <- as.Date(date)
  runs <- rle(close < cummax(close))
  ends <- cumsum(runs$lengths)[runs$values]
  starts <- ends - runs$lengths[runs$values] + 1L
  peak <- starts - 1L
  trough <- peak + vapply(seq_along(starts), function(i) which.min(close[starts[i]:ends[i]]), integer(1))
  ongoing <- ends == n
  recovery <- ifelse(ongoing, NA_integer_, ends + 1L)
  last <- ifelse(ongoing, n, recovery)
  days <- function(from, to) as.numeric(date[to] - date[from])
  episodes <- data.frame(
    peak_date = date[peak],
    peak_price = close[peak],
    trough_date = date[trough],
    trough_price = close[trough],
    depth_pct = (close[trough] / close[peak] - 1) * 100,
    days_to_trough = days(peak, trough),
    recovery_date = date[recovery],
    days_to_recover = days(trough, recovery),
    days_total = days(peak, last),
    ongoing = ongoing
  )
  episodes <- episodes[episodes$depth_pct <= -min_depth, ]
  episodes <- episodes[order(episodes$depth_pct, episodes$peak_date), ]
  rownames(episodes) <- NULL
  return(episodes)
}
##########################################################################################
# ANALYZE THE DRAWDOWNS OF A COIN
##########################################################################################
#' @title Analyze the drawdowns of a coin
#' @description Computes how far a coin is below its all-time high, and how that compares with
#'   its earlier falls, found as in [compute_drawdown_episodes()].
#' @details **Now**: the last close against the all-time high, the lowest close since that
#'   high, the rise the price needs to get back to it, and the earlier falls that went at least
#'   as deep as the current one has so far: how many days they took to get back to their high.
#'
#'   **The history**: the falls of at least `min_depth` percent, the deepest first, the share
#'   of days that closed that far below the high, and the days that closed at a new all-time
#'   high.
#'
#'   With the close \eqn{P_t} of day \eqn{t} and the highest close up to that day
#'   \eqn{H_t = \max_{s \le t} P_s}, the drawdown of the day, in percent, is
#'   \deqn{D_t = \left(\frac{P_t}{H_t} - 1\right) \times 100}
#'   Of the last day \eqn{n}, the rise needed to get back to the high is
#'   \deqn{\left(\frac{H_n}{P_n} - 1\right) \times 100}
#'   With \eqn{m} the `min_depth`, the share of the days that closed at least \eqn{m} percent
#'   below the high is
#'   \deqn{share\_under = \frac{100}{n} \sum_{t=1}^{n} 1(D_t \le -m)}
#'   where \eqn{1(\cdot)} is 1 when its condition holds and 0 otherwise, and the number of new
#'   highs is \eqn{\sum_{t=2}^{n} 1(P_t > H_{t-1})}.
#' @param history price history of one coin from [get_history()], with all of it: the highs
#'   are those of the history given
#' @param min_depth smallest fall of the history to list, in percent below the high
#' @return `NULL` when there are fewer than 2 prices, or a list with:
#'   \describe{
#'     \item{coin, first_date, last_date, min_depth}{What was analyzed.}
#'     \item{now}{`date` and `close` of the last day, `drawdown_pct`, `high_date`
#'       and `high_price` of the all-time high, `days_since_high`, and
#'       `rise_needed_pct` to get back to it. While the price is below the
#'       high also `low_date` and `low_price`, the lowest close since the
#'       high, `deepest_pct` how far that is below it, `rank` of the current
#'       fall among all the falls of the history by that depth, 1 for the
#'       deepest, and `earlier`, the earlier falls at least as deep, as rows of
#'       [compute_drawdown_episodes()]. At the high, `previous` holds the last fall of
#'       at least `min_depth` percent, or no rows.}
#'     \item{episodes}{The falls of at least `min_depth` percent from
#'       [compute_drawdown_episodes()], with their `rank` in front, 1 for the
#'       deepest.}
#'     \item{series}{A row per day: `date`, `close`, `high` (the all-time
#'       high so far) and `drawdown_pct` (see [compute_drawdown()]).}
#'     \item{share_under}{Percent of the days that closed at least
#'       `min_depth` percent below the high.}
#'     \item{new_highs}{Days that closed at a new all-time high, the first
#'       day of the history left out.}
#'   }
#' @importFrom utils head
#' @export
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' analysis <- compute_drawdown_analysis(history = history)
#' analysis$now$drawdown_pct
#' analysis$episodes
#' generate_drawdown_text(analysis = analysis)
compute_drawdown_analysis <- function(history, min_depth = 20) {
  check_one(history = history)
  history <- history[is.finite(history$close) & history$close > 0, ]
  history <- history[order(history$timestamp), ]
  n <- nrow(history)
  if (n < 2) {
    return(NULL)
  }
  close <- history$close
  date <- as.Date(history$timestamp)
  high <- cummax(close)
  from_high <- compute_drawdown(close = close)
  all <- compute_drawdown_episodes(close = close, date = date)
  at_high <- max(which(close >= high))
  now <- list(
    date = date[n],
    close = close[n],
    drawdown_pct = from_high[n],
    high_date = date[at_high],
    high_price = close[at_high],
    days_since_high = as.numeric(date[n] - date[at_high]),
    rise_needed_pct = (close[at_high] / close[n] - 1) * 100
  )
  episodes <- all[all$depth_pct <= -min_depth, ]
  episodes <- data.frame(rank = seq_len(nrow(episodes)), episodes)
  if (any(all$ongoing)) {
    current <- all[all$ongoing, ]
    past <- all[!all$ongoing, ]
    now$low_date <- current$trough_date
    now$low_price <- current$trough_price
    now$deepest_pct <- current$depth_pct
    now$rank <- sum(past$depth_pct < current$depth_pct) + 1
    now$earlier <- past[past$depth_pct <= current$depth_pct, ]
  } else {
    now$previous <- utils::head(episodes[order(episodes$peak_date, decreasing = TRUE), ], 1)
  }
  result <- list(
    coin = unique(history$name_symbol),
    first_date = date[1],
    last_date = date[n],
    min_depth = min_depth,
    now = now,
    episodes = episodes,
    series = data.frame(date = date, close = close, high = high, drawdown_pct = from_high),
    share_under = mean(from_high <= -min_depth) * 100,
    new_highs = sum(close[-1] > high[-n])
  )
  return(result)
}
##########################################################################################
# WRITE A DATE WITH ITS YEAR
##########################################################################################
#' @title Write a date with its year
#' @description Writes a date as day, month and year, such as "10 Nov 2021".
#' @param date dates
#' @return character vector, one string per date
#' @noRd
#' @examples
#' golemcrypto:::format_long_date(date = as.Date("2021-11-10"))
format_long_date <- function(date) {
  result <- paste(format_short_date(date = date), format(date, "%Y"))
  return(result)
}
##########################################################################################
# WRITE A NUMBER OF DAYS
##########################################################################################
#' @title Write a number of days
#' @description Writes a number of days with its unit, such as "1 day" or "1,234 days".
#' @param days numbers of days
#' @return character vector, one string per number
#' @noRd
#' @examples
#' golemcrypto:::format_days(days = c(1, 1234))
format_days <- function(days) {
  result <- paste(format_number(x = days, digits = 0), ifelse(!is.na(days) & days == 1, "day", "days"))
  return(result)
}
##########################################################################################
# WRITE A SPREAD OF DAYS
##########################################################################################
#' @title Write a spread of days
#' @description Writes one number of days, or the range and the median of several.
#' @param days numbers of days
#' @return character string, such as "30 to 400 days (median 120)"
#' @importFrom stats median
#' @noRd
#' @examples
#' golemcrypto:::format_spread(days = c(30, 120, 400))
#' golemcrypto:::format_spread(days = 45)
format_spread <- function(days) {
  if (length(days) == 1) {
    result <- format_days(days = days)
  } else {
    result <- sprintf(
      "%s to %s days (median %s)",
      format_number(x = min(days), digits = 0), format_number(x = max(days), digits = 0), format_number(x = stats::median(days), digits = 0)
    )
  }
  return(result)
}
##########################################################################################
# WRITE A NUMBER OF FALLS
##########################################################################################
#' @title Write a number of falls
#' @description Writes a number of falls with its unit, such as "1 fall" or "12 falls".
#' @param count number of falls
#' @return character string
#' @noRd
#' @examples
#' golemcrypto:::format_falls(count = 1)
#' golemcrypto:::format_falls(count = 12)
format_falls <- function(count) {
  result <- if (count == 1) "1 fall" else paste(format_number(x = count, digits = 0), "falls")
  return(result)
}
##########################################################################################
# WRITE THE DRAWDOWN ANALYSIS IN WORDS
##########################################################################################
#' @title Write the drawdown analysis in words
#' @description Builds sentences from the numbers of [compute_drawdown_analysis()], for the Drawdowns
#'   tab.
#' @param analysis result of [compute_drawdown_analysis()]
#' @return list with `now` and `history`, each with a `headline` and `points`, a character
#'   vector of sentences
#' @export
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' generate_drawdown_text(
#'   analysis = compute_drawdown_analysis(history = history)
#' )
generate_drawdown_text <- function(analysis) {
  result <- list(now = generate_drawdown_now_text(analysis = analysis), history = generate_drawdown_history_text(analysis = analysis))
  return(result)
}
##########################################################################################
# WRITE THE CURRENT FALL IN WORDS
##########################################################################################
#' @title Write the current fall in words
#' @description Builds the sentences about the current fall of a coin from its all-time high.
#' @param analysis result of [compute_drawdown_analysis()]
#' @return list with a `headline` and `points`
#' @keywords internal
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' golemcrypto:::generate_drawdown_now_text(
#'   analysis = compute_drawdown_analysis(history = history)
#' )
generate_drawdown_now_text <- function(analysis) {
  now <- analysis$now
  depth <- analysis$min_depth
  if (now$drawdown_pct == 0) {
    previous <- now$previous
    points <- c(
      sprintf("The last close, %s on %s, is the highest in the coin's history.", format_price(x = now$close), format_long_date(date = now$date)),
      if (nrow(previous) == 0) {
        sprintf("It has had no fall of %d%% or more from a high.", depth)
      } else {
        sprintf(
          "The last fall of %d%% or more went %s%% from the high of %s, down to %s on %s; the price was back at the high on %s, %s after the peak.",
          depth, format_signed(x = previous$depth_pct), format_long_date(date = previous$peak_date), format_price(x = previous$trough_price),
          format_long_date(date = previous$trough_date), format_long_date(date = previous$recovery_date), format_days(days = previous$days_total)
        )
      }
    )
    return(list(headline = "Now: at an all-time high", points = points))
  }
  earlier <- now$earlier
  rank <- if (now$rank == 1) "its deepest fall ever" else paste("its", format_ordinal(x = now$rank), "deepest fall")
  points <- c(
    sprintf(
      "The all-time high: %s on %s, %s ago. The lowest close since: %s on %s, %s%%.",
      format_price(x = now$high_price), format_long_date(date = now$high_date), format_days(days = now$days_since_high),
      format_price(x = now$low_price), format_long_date(date = now$low_date), format_signed(x = now$deepest_pct)
    ),
    sprintf("Back to the high takes a rise of %s%% from the last close of %s.", format_signed(x = now$rise_needed_pct), format_price(x = now$close)),
    if (nrow(earlier) == 0) {
      sprintf("No earlier fall went as deep as %s%%.", format_signed(x = now$deepest_pct))
    } else {
      sprintf(
        "Earlier falls as deep as %s%% or deeper: %d. They got back to their high %s after the peak, and %s after the trough. This fall has lasted %s so far.",
        format_signed(x = now$deepest_pct), nrow(earlier), format_spread(days = earlier$days_total), format_spread(days = earlier$days_to_recover),
        format_days(days = now$days_since_high)
      )
    }
  )
  result <- list(
    headline = sprintf("Now: %s%% from the all-time high, in %s", format_signed(x = now$drawdown_pct), rank),
    points = points
  )
  return(result)
}
##########################################################################################
# WRITE THE FALLS OF THE HISTORY IN WORDS
##########################################################################################
#' @title Write the falls of the history in words
#' @description Builds the sentences about the deepest fall, the typical fall and the days
#'   under the high of a coin's history.
#' @param analysis result of [compute_drawdown_analysis()]
#' @return list with a `headline` and `points`
#' @importFrom stats median
#' @keywords internal
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' golemcrypto:::generate_drawdown_history_text(
#'   analysis = compute_drawdown_analysis(history = history)
#' )
generate_drawdown_history_text <- function(analysis) {
  episodes <- analysis$episodes
  depth <- analysis$min_depth
  since <- format_long_date(date = analysis$first_date)
  days <- as.numeric(analysis$last_date - analysis$first_date) + 1
  highs <- sprintf(
    "Of its %s, %s%% closed %d%% or more below the high so far, and %s set a new all-time high.",
    format_days(days = days), format_number(x = analysis$share_under, digits = 0), depth, if (analysis$new_highs == 0) "no day" else format_days(days = analysis$new_highs)
  )
  if (nrow(episodes) == 0) {
    return(list(headline = sprintf("Since %s: no fall of %d%% or more", since, depth), points = highs))
  }
  deepest <- episodes[1, ]
  end <- if (deepest$ongoing) {
    "it has not gotten back to the high yet"
  } else {
    sprintf("the price was back at the high on %s, %s after the peak", format_long_date(date = deepest$recovery_date), format_days(days = deepest$days_total))
  }
  done <- episodes[!episodes$ongoing, ]
  typical <- if (nrow(episodes) >= 3 && nrow(done) >= 2) {
    sprintf(
      "The median fall: %s%%, with the trough %s after the peak; the falls that ended got back to the high a median of %s after it.",
      format_signed(x = stats::median(episodes$depth_pct)), format_days(days = stats::median(episodes$days_to_trough)), format_days(days = stats::median(done$days_total))
    )
  }
  result <- list(
    headline = sprintf("Since %s: %s of %d%% or more", since, format_falls(count = nrow(episodes)), depth),
    points = c(
      sprintf(
        "The deepest: %s%%, from %s on %s to %s on %s; %s.",
        format_signed(x = deepest$depth_pct), format_price(x = deepest$peak_price), format_long_date(date = deepest$peak_date),
        format_price(x = deepest$trough_price), format_long_date(date = deepest$trough_date), end
      ),
      typical,
      highs
    )
  )
  return(result)
}
##########################################################################################
# DRAWDOWN TABLE
##########################################################################################
#' @title Compute the falls of a drawdown analysis as a table
#' @description Computes the table behind the CSV button of the Drawdowns tab.
#' @param analysis result of [compute_drawdown_analysis()]
#' @return the `episodes` of the analysis, with the depth renamed `fall_pct`
#' @keywords internal
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' head(golemcrypto:::compute_drawdown_falls(
#'   analysis = compute_drawdown_analysis(history = history)
#' ))
compute_drawdown_falls <- function(analysis) {
  episodes <- analysis$episodes
  names(episodes)[names(episodes) == "depth_pct"] <- "fall_pct"
  return(episodes)
}
