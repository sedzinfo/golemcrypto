##########################################################################################
# PERIODS
##########################################################################################
#' @title Describe the periods of the seasonality analysis
#' @description Lists, for each period, the name of its groups, in the chart, the table and
#'   the CSV file, and the words of the text.
#' @noRd
#' @examples
#' \dontrun{
#' seasonality_periods$month$groups
#' names(seasonality_periods)
#' }
seasonality_periods <- list(
  day = list(group = "Day of the week", unit = "day", units = "days", groups = "days of the week", title = "returns by day of the week", digits = 2),
  week = list(group = "Week of the year", unit = "week", units = "weeks", groups = "weeks of the year", title = "returns by week of the year", digits = 1),
  month = list(group = "Month", unit = "month", units = "months", groups = "months", title = "returns by month", digits = 1),
  year = list(group = "Year of the cycle", unit = "year", units = "years", groups = "years of the cycle", title = "returns by year of the cycle", digits = 1),
  turn = list(
    group = "Days", unit = "day", units = "days", groups = "turn of the month and the rest of the month",
    title = "the turn of the month", digits = 2, effect = TRUE, per = "a day",
    about = "The turn of the month is the last day of a month and the first 3 of the next, the days on which stock markets tend to rise, as salaries and pension contributions are invested."
  ),
  santa = list(
    group = "Days", unit = "day", units = "days", groups = "days of the Santa rally and the other days",
    title = "the Santa rally", digits = 2, effect = TRUE, per = "a day",
    about = "The Santa rally is the last 5 days of December and the first 2 of January, the days on which Yale Hirsch found in 1972 that US stocks tend to rise."
  ),
  half = list(
    group = "Half of the year", unit = "half-year", units = "half-years", groups = "two halves of the year",
    title = "Sell in May, May to October against November to April", digits = 1, effect = TRUE, per = "a half-year",
    about = "\"Sell in May and go away\": May to October runs from the close of 30 April to the close of 31 October, and November to April from there to the close of the next 30 April."
  )
)
#' @title List the periods that compare days of a calendar effect with the rest
#' @description Lists the periods of the seasonality analysis whose returns are those of the
#'   days, put in two groups by [compute_effect_days()].
#' @noRd
#' @examples
#' \dontrun{
#' effect_day_periods
#' }
effect_day_periods <- c("turn", "santa")
#' @title List the names of the weekdays
#' @description Lists the names of the days of the week, from Monday, in English whatever the
#'   locale.
#' @noRd
#' @examples
#' \dontrun{
#' weekday_names
#' }
weekday_names <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
#' @title List the names of the years of the halving cycle
#' @description Lists the names of the four years of Bitcoin's halving cycle, from the halving
#'   year.
#' @noRd
#' @examples
#' \dontrun{
#' cycle_names
#' }
cycle_names <- c("Halving year", "Halving + 1", "Halving + 2", "Halving + 3")
##########################################################################################
# PERIOD BOUNDS
##########################################################################################
#' @title Compute the first and last day of periods
#' @description Computes the first and the last day of the period of each date.
#' @details Weeks run from Monday to Sunday, as in ISO 8601. Weekdays are worked out from the
#'   date itself, not from the names of the locale.
#' @param date dates
#' @param period `"day"`, `"week"`, `"month"`, `"year"` or `"half"`, the halves of the year
#'   from May to October and from November to April
#' @return list with the `start` and the `end` of the period of each date
#' @keywords internal
#' @examples
#' golemcrypto:::compute_period_bounds(
#'   date = as.Date(c("2024-02-14", "2024-12-31")),
#'   period = "week"
#' )
compute_period_bounds <- function(date, period) {
  date <- as.Date(date)
  year <- as.POSIXlt(date)$year + 1900
  month <- as.POSIXlt(date)$mon + 1
  start <- switch(period,
    day = date,
    week = date - (as.POSIXlt(date)$wday + 6) %% 7,
    month = as.Date(format(date, "%Y-%m-01")),
    year = as.Date(format(date, "%Y-01-01")),
    half = as.Date(ifelse(month %in% 5:10, paste0(year, "-05-01"), paste0(year - (month <= 4), "-11-01")))
  )
  end <- switch(period,
    day = date,
    week = start + 6,
    # the first of the next month, less a day
    month = as.Date(format(start + 31, "%Y-%m-01")) - 1,
    year = as.Date(format(date, "%Y-12-31")),
    half = {
      start_year <- as.POSIXlt(start)$year + 1900
      as.Date(ifelse(as.POSIXlt(start)$mon == 4, paste0(start_year, "-10-31"), paste0(start_year + 1, "-04-30")))
    }
  )
  result <- list(start = start, end = end)
  return(result)
}
##########################################################################################
# ISO WEEK
##########################################################################################
#' @title Compute the ISO 8601 week number of dates
#' @description Computes the week of the year of each date, from 1 to 53.
#' @details Week 1 is the week, Monday to Sunday, with the first Thursday of the year, so the
#'   last days of December can be in week 1 and the first days of January in week 52 or 53 of
#'   the year before.
#' @param date dates
#' @return integer vector from 1 to 53
#' @keywords internal
#' @examples
#' golemcrypto:::compute_iso_week(
#'   date = as.Date(c("2021-01-03", "2024-01-01", "2024-12-30"))
#' )
compute_iso_week <- function(date) {
  date <- as.Date(date)
  thursday <- date - (as.POSIXlt(date)$wday + 6) %% 7 + 3
  result <- as.integer(as.POSIXlt(thursday)$yday %/% 7 + 1)
  return(result)
}
##########################################################################################
# CALENDAR EFFECT DAYS
##########################################################################################
#' @title Compute the days of a calendar effect
#' @description Computes whether each day is in or out of a calendar effect.
#' @details Coins trade every day, so the days are those of the calendar:
#'   \describe{
#'     \item{turn}{The turn of the month: the last day of a month and the
#'       first 3 of the next.}
#'     \item{santa}{The Santa rally: the last 5 days of December, from the
#'       27th, and the first 2 of January.}
#'   }
#' @param date dates
#' @param period `"turn"` or `"santa"`
#' @return factor as long as `date`, the days in the effect first
#' @keywords internal
#' @examples
#' days <- as.Date("2024-12-25") + 0:10
#' data.frame(
#'   days,
#'   group = golemcrypto:::compute_effect_days(date = days, period = "santa")
#' )
compute_effect_days <- function(date, period = c("turn", "santa")) {
  period <- match.arg(period)
  date <- as.Date(date)
  day <- as.POSIXlt(date)$mday
  month <- as.POSIXlt(date)$mon + 1
  levels <- switch(period,
    turn = c("Turn of the month", "Rest of the month"),
    santa = c("Santa rally", "Other days")
  )
  inside <- switch(period,
    # the last day of a month is the one before the first of the next
    turn = day <= 3 | as.POSIXlt(date + 1)$mday == 1,
    santa = (month == 12 & day >= 27) | (month == 1 & day <= 2)
  )
  result <- factor(ifelse(inside, levels[1], levels[2]), levels = levels)
  return(result)
}
##########################################################################################
# COMPUTE THE RETURNS OF THE PERIODS OF A COIN
##########################################################################################
#' @title Compute the returns of the periods of a coin
#' @description Computes the return of each complete period of a coin, in percent, as in
#'   [compute_monthly_returns()].
#' @details With \eqn{C_k} the last close of period \eqn{k}, the return of the period is
#'   \deqn{r_k = \left(\frac{C_k}{C_{k-1}} - 1\right) \times 100}
#'   Only complete periods count: the period and the one before must both have a close on
#'   their last day. The first period, which has none before it, the current one, which has
#'   not ended, and the periods next to missing days are left out.
#'
#'   Each return is put in a group: the day of the week for days, the ISO 8601 week of the
#'   year for weeks (Monday to Sunday), the month for months, and the year of the 4-year cycle
#'   of Bitcoin's halvings for years. The halvings came in 2012, 2016, 2020 and 2024, so a
#'   year divisible by 4 is a halving year and 2025 is "Halving + 1".
#'
#'   The calendar effects put the returns in two groups: `"turn"` and `"santa"` split the
#'   returns of the days into those in and out of the turn of the month or the Santa rally
#'   (see [compute_effect_days()]), and `"half"` splits them into the halves of the year, May
#'   to October and November to April, of "Sell in May and go away".
#' @param history price history of one coin from [get_history()], with `timestamp` and
#'   `close` columns
#' @param period `"day"`, `"week"`, `"month"` or `"year"`, or a calendar effect: `"turn"`,
#'   `"santa"` or `"half"`
#' @return data frame with a row per complete period, the oldest first:
#'   `start` and `end`, the first and last day of the period, `group`, a
#'   factor with the groups in their natural order, and `return_pct`
#' @export
#' @examples
#' history <- data.frame(
#'   timestamp = as.Date("2024-01-01") + 0:120,
#'   close = 100 * cumprod(c(1, rep(1.002, 120)))
#' )
#' compute_seasonal_returns(history = history, period = "month")
#' head(compute_seasonal_returns(history = history, period = "day"))
compute_seasonal_returns <- function(history, period = c("day", "week", "month", "year", "turn", "santa", "half")) {
  period <- match.arg(period)
  check_one(history = history)
  history <- history[is.finite(history$close) & history$close > 0, ]
  history <- history[order(history$timestamp), ]
  if (period %in% effect_day_periods) {
    returns <- compute_seasonal_returns(history = history, period = "day")
    returns$group <- compute_effect_days(date = returns$start, period = period)
    return(returns)
  }
  date <- as.Date(history$timestamp)
  bounds <- compute_period_bounds(date = date, period = period)
  # the last close of each period
  last <- !duplicated(bounds$start, fromLast = TRUE)
  start <- bounds$start[last]
  end <- bounds$end[last]
  last_date <- date[last]
  close <- history$close[last]
  n <- length(close)
  if (n < 2) {
    return(data.frame(start = as.Date(character()), end = as.Date(character()), group = factor(), return_pct = numeric()))
  }
  previous <- c(NA, seq_len(n - 1))
  complete <- c(FALSE, last_date[-1] == end[-1] & last_date[-n] == start[-1] - 1)
  returns <- data.frame(
    start = start,
    end = end,
    return_pct = (close / close[previous] - 1) * 100
  )[complete, ]
  returns$group <- switch(period,
    day = factor(weekday_names[(as.POSIXlt(returns$start)$wday + 6) %% 7 + 1], levels = weekday_names),
    week = factor(compute_iso_week(date = returns$start), levels = 1:53),
    month = factor(month.abb[as.POSIXlt(returns$start)$mon + 1], levels = month.abb),
    year = factor(cycle_names[as.POSIXlt(returns$start)$year %% 4 + 1], levels = cycle_names),
    half = factor(ifelse(as.POSIXlt(returns$start)$mon == 4, "May to October", "November to April"),
      levels = c("May to October", "November to April")
    )
  )
  rownames(returns) <- NULL
  return(returns[c("start", "end", "group", "return_pct")])
}
##########################################################################################
# SEASONALITY ANALYSIS
##########################################################################################
#' @title Analyze the seasonality of a coin
#' @description Asks whether some days of the week, weeks of the year, months or years of the
#'   halving cycle bring better returns than others.
#' @details The returns of the complete periods (see [compute_seasonal_returns()]) are summed up by
#'   group, and a Kruskal-Wallis test asks whether the differences between the groups are
#'   larger than chance would give. The test compares the ranks of the returns, so a few
#'   extreme months do not decide it, but it takes the returns as independent, which crypto
#'   returns are only roughly: calm and wild stretches come in runs.
#'
#'   Of the \eqn{n_g} returns \eqn{r_i} of a group \eqn{g}, the table has the mean
#'   \eqn{\bar{r}_g = \frac{1}{n_g} \sum_i r_i}, the median, the best and the worst, and the
#'   share of the returns above 0,
#'   \deqn{up\_pct_g = \frac{100}{n_g} \sum_i 1(r_i > 0)}
#'   With \eqn{k} groups, \eqn{N} returns in all and \eqn{R_g} the sum of the ranks of the
#'   returns of group \eqn{g} among all of them, the Kruskal-Wallis statistic is
#'   \deqn{H = \frac{\frac{12}{N (N + 1)} \sum_{g=1}^{k} \frac{R_g^2}{n_g} - 3 (N + 1)}{1 -
#'   \sum_j (t_j^3 - t_j) / (N^3 - N)}}
#'   where \eqn{t_j} is the number of returns tied at the \eqn{j}-th tied value. The p-value
#'   is the chance that a chi-squared variable with \eqn{k - 1} degrees of freedom is at least
#'   \eqn{H}.
#'
#'   The calendar effects (`"turn"`, `"santa"` and `"half"`, see [compute_seasonal_returns()]) have
#'   two groups, the returns in the effect and the rest, for which the test is the same as a
#'   Wilcoxon rank-sum test.
#' @param history price history of one coin from [get_history()], with all of it
#' @param period `"day"`, `"week"`, `"month"` or `"year"`, or a calendar effect: `"turn"`
#'   (the turn of the month), `"santa"` (the Santa rally) or `"half"` (Sell in May)
#' @return `NULL` when the history has no complete period with one before
#'   it, or a list with:
#'   \describe{
#'     \item{coin, period}{What was analyzed.}
#'     \item{returns}{The returns of [compute_seasonal_returns()].}
#'     \item{groups}{A row per group that has returns, in their natural
#'       order: `group`, `returns` (how many), `mean_pct`, `median_pct`,
#'       `up_pct` (the share of the returns above 0), `best_pct` and
#'       `worst_pct`.}
#'     \item{all}{The same numbers for all the returns together, as a list.}
#'     \item{p_value}{The p-value of the Kruskal-Wallis test, `NA` when
#'       fewer than two groups have returns, or no group has two.}
#'   }
#' @export
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' analysis <- compute_seasonality_analysis(history = history, period = "month")
#' analysis$groups
#' analysis$p_value
#' generate_seasonality_text(analysis = analysis)
compute_seasonality_analysis <- function(history, period = c("day", "week", "month", "year", "turn", "santa", "half")) {
  period <- match.arg(period)
  returns <- compute_seasonal_returns(history = history, period = period)
  if (nrow(returns) == 0) {
    return(NULL)
  }
  summarise <- function(x) {
    result <- list(
      returns = length(x), mean_pct = mean(x), median_pct = stats::median(x), up_pct = mean(x > 0) * 100,
      best_pct = max(x), worst_pct = min(x)
    )
    return(result)
  }
  groups <- droplevels(returns$group)
  rows <- lapply(split(returns$return_pct, groups), function(x) as.data.frame(summarise(x)))
  table <- data.frame(group = factor(levels(groups), levels = levels(groups)), do.call(rbind, rows), row.names = NULL)
  p_value <- if (nlevels(groups) >= 2 && any(table$returns >= 2)) {
    tryCatch(stats::kruskal.test(returns$return_pct, groups)$p.value, error = function(e) NA_real_)
  } else {
    NA_real_
  }
  # returns that are all the same give no statistic, and no difference between the groups
  if (is.nan(p_value)) p_value <- 1
  result <- list(
    coin = unique(history$name_symbol),
    period = period,
    returns = returns,
    groups = table,
    all = summarise(returns$return_pct),
    p_value = p_value
  )
  return(result)
}
##########################################################################################
# WRITE A P-VALUE
##########################################################################################
#' @title Write a p-value
#' @description Writes a p-value for the text, such as "p = 0.023", or "p < 0.001" below that.
#' @param p p-value
#' @return character string
#' @noRd
#' @examples
#' golemcrypto:::format_p_value(p = 0.0004)
#' golemcrypto:::format_p_value(p = 0.0231)
format_p_value <- function(p) {
  result <- if (p < 0.001) "p < 0.001" else paste("p =", format(signif(p, 2), scientific = FALSE))
  return(result)
}
##########################################################################################
# COMPUTE THE DIGITS OF THE RETURNS OF A PERIOD
##########################################################################################
#' @title Compute the digits of the returns of a period
#' @description Computes the number of decimals with which the returns of a period are written.
#' @param period period of the seasonality analysis, a name of `seasonality_periods`
#' @return number of decimals
#' @noRd
#' @examples
#' \dontrun{
#' compute_return_digits(period = "day")
#' compute_return_digits(period = "month")
#' }
compute_return_digits <- function(period) {
  result <- seasonality_periods[[period]]$digits
  return(result)
}
##########################################################################################
# WRITE THE NAME OF A GROUP
##########################################################################################
#' @title Write the name of a group
#' @description Writes the name of a group of returns for the text, such as "March" or
#'   "week 12".
#' @param group name of the group
#' @param period period of the seasonality analysis
#' @return character vector, one string per group
#' @noRd
#' @examples
#' golemcrypto:::generate_group_label(group = "Mar", period = "month")
#' golemcrypto:::generate_group_label(group = 12, period = "week")
generate_group_label <- function(group, period) {
  result <- switch(period,
    week = paste("week", group),
    month = month.name[match(as.character(group), month.abb)],
    as.character(group)
  )
  return(result)
}
##########################################################################################
# WRITE THE LINE OF A GROUP
##########################################################################################
#' @title Write the line of a group
#' @description Writes a sentence with the mean and the median return of a group and how many
#'   times it was up.
#' @param row one row of the `groups` of [compute_seasonality_analysis()]
#' @param period period of the seasonality analysis
#' @return character string
#' @noRd
#' @examples
#' row <- data.frame(
#'   group = "Mar",
#'   mean_pct = 4.25,
#'   median_pct = 2.1,
#'   up_pct = 62.5,
#'   returns = 8
#' )
#' golemcrypto:::generate_group_line(row = row, period = "month")
generate_group_line <- function(row, period) {
  digits <- compute_return_digits(period = period)
  label <- generate_group_label(group = row$group, period = period)
  result <- sprintf(
    "%s: mean %s%%, median %s%%, up %s of %s times (%s%%).",
    paste0(toupper(substr(label, 1, 1)), substring(label, 2)), format_signed(x = row$mean_pct, digits = digits), format_signed(x = row$median_pct, digits = digits),
    format_number(x = round(row$up_pct * row$returns / 100), digits = 0), format_number(x = row$returns, digits = 0), format_number(x = row$up_pct, digits = 0)
  )
  return(result)
}
##########################################################################################
# WRITE THE SEASONALITY ANALYSIS IN WORDS
##########################################################################################
#' @title Write the seasonality analysis in words
#' @description Builds sentences from the numbers of [compute_seasonality_analysis()], for the
#'   Seasonality tab: the best and the worst group, or for a calendar effect its two groups,
#'   and whether the differences between the groups could be chance.
#' @param analysis result of [compute_seasonality_analysis()]
#' @return list with `groups` and `chance`, each with a `headline` and `points`, a character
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
#' generate_seasonality_text(
#'   analysis = compute_seasonality_analysis(history = history, period = "day")
#' )
generate_seasonality_text <- function(analysis) {
  result <- list(groups = generate_seasonality_groups_text(analysis = analysis), chance = generate_seasonality_chance_text(analysis = analysis))
  return(result)
}
##########################################################################################
# WRITE THE BEST AND THE WORST GROUP IN WORDS
##########################################################################################
#' @title Write the best and the worst group in words
#' @description Builds the sentences about the best and the worst group by the mean return.
#' @details The groups compared are those with at least half the returns of the largest group:
#'   week 53, which only some years have, would otherwise often come first or last by luck. A
#'   calendar effect gives both of its groups, however few the returns of the effect, and how
#'   the effect is defined.
#' @param analysis result of [compute_seasonality_analysis()]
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
#' analysis <- compute_seasonality_analysis(history = history, period = "month")
#' golemcrypto:::generate_seasonality_groups_text(analysis = analysis)
generate_seasonality_groups_text <- function(analysis) {
  words <- seasonality_periods[[analysis$period]]
  digits <- compute_return_digits(period = analysis$period)
  groups <- analysis$groups
  label <- function(group) generate_group_label(group = group, period = analysis$period)
  all <- analysis$all
  together <- sprintf(
    "All %s %s together: mean %s%%, median %s%%, up %s%% of the time.",
    format_number(x = all$returns, digits = 0), words$units, format_signed(x = all$mean_pct, digits = digits), format_signed(x = all$median_pct, digits = digits), format_number(x = all$up_pct, digits = 0)
  )
  if (isTRUE(words$effect)) {
    # "rest of the month" in the middle of a sentence, but "November to April"
    lower <- function(text) if (analysis$period == "half") text else tolower(text)
    # the effect against the rest: both groups, however few the returns of the effect
    points <- c(vapply(seq_len(nrow(groups)), function(i) generate_group_line(row = groups[i, ], period = analysis$period), ""), together, words$about)
    headline <- if (nrow(groups) == 2) {
      sprintf(
        "%s: mean %s%% %s; %s: %s%%",
        label(groups$group[1]), format_signed(x = groups$mean_pct[1], digits = digits), words$per,
        lower(label(groups$group[2])), format_signed(x = groups$mean_pct[2], digits = digits)
      )
    } else {
      sprintf("Only %s so far: mean %s%% %s", lower(label(groups$group[1])), format_signed(x = groups$mean_pct[1], digits = digits), words$per)
    }
    return(list(headline = headline, points = points))
  }
  # a group with few returns, such as week 53, which only some years have, owes its rank to luck
  few <- groups$returns < max(groups$returns) / 2
  ranked <- groups[!few, ]
  best <- ranked[which.max(ranked$mean_pct), ]
  worst <- ranked[which.min(ranked$mean_pct), ]
  points <- c(
    generate_group_line(row = best, period = analysis$period),
    if (nrow(ranked) > 1) generate_group_line(row = worst, period = analysis$period),
    if (any(few)) {
      sprintf(
        "Left out of the best and the worst, with fewer than half the returns of the others: %s.",
        paste0(label(groups$group[few]), " (", groups$returns[few], ")", collapse = ", ")
      )
    },
    together,
    if (analysis$period == "year") {
      "The cycle follows Bitcoin's halvings, every four years: the halving years were 2012, 2016, 2020 and 2024, so Halving + 1 is 2013, 2017, 2021 and 2025."
    }
  )
  headline <- if (nrow(ranked) > 1) {
    sprintf(
      "Best %s: %s, mean %s%%; worst: %s, %s%%",
      if (analysis$period == "year") "year of the cycle" else words$unit,
      label(best$group), format_signed(x = best$mean_pct, digits = digits), label(worst$group), format_signed(x = worst$mean_pct, digits = digits)
    )
  } else {
    sprintf("Only %s so far: mean %s%%", label(best$group), format_signed(x = best$mean_pct, digits = digits))
  }
  result <- list(headline = headline, points = points)
  return(result)
}
##########################################################################################
# WRITE WHETHER THE DIFFERENCES COULD BE CHANCE
##########################################################################################
#' @title Write whether the differences could be chance
#' @description Builds the sentences about the Kruskal-Wallis test of the differences between
#'   the groups.
#' @param analysis result of [compute_seasonality_analysis()]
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
#' analysis <- compute_seasonality_analysis(history = history, period = "month")
#' golemcrypto:::generate_seasonality_chance_text(analysis = analysis)
generate_seasonality_chance_text <- function(analysis) {
  words <- seasonality_periods[[analysis$period]]
  groups <- analysis$groups
  returns <- analysis$returns
  p <- analysis$p_value
  span <- sprintf(
    "The returns run from %s to %s: %s %s, %s per group.",
    format_long_date(date = min(returns$start)), format_long_date(date = max(returns$end)), format_number(x = nrow(returns), digits = 0), words$units,
    if (min(groups$returns) == max(groups$returns)) format_number(x = min(groups$returns), digits = 0) else paste(format_number(x = min(groups$returns), digits = 0), "to", format_number(x = max(groups$returns), digits = 0))
  )
  if (is.na(p)) {
    return(list(
      headline = paste("Too few", words$units, "to test"),
      points = c(span, sprintf("Testing whether the %s differ takes returns in at least two of them, and two in one.", words$groups))
    ))
  }
  luck <- if (isTRUE(words$effect)) {
    "The effect got its name in the stock market, and a pattern of the past need not hold: the crypto market has changed a lot since 2013."
  } else {
    sprintf(
      "With %d %s to pick from, the best one looks good partly by luck, and a pattern of the past need not hold: the crypto market has changed a lot since 2013.",
      nrow(groups), words$groups
    )
  }
  test <- sprintf(
    "A Kruskal-Wallis test asks whether the returns of the %s could all come from the same distribution: %s, so differences as large as these would turn up %s.",
    words$groups, format_p_value(p = p),
    if (p < 0.001) "less than once in 1,000 histories in which they did not matter" else sprintf("in about %s%% of histories in which they did not matter", format_number(x = p * 100, digits = if (p < 0.01) 1 else 0))
  )
  result <- list(
    headline = if (p < 0.05) {
      sprintf("The %s differ by more than chance usually gives (%s)", words$groups, format_p_value(p = p))
    } else {
      sprintf("The differences between the %s could well be chance (%s)", words$groups, format_p_value(p = p))
    },
    points = c(test, span, luck)
  )
  return(result)
}
##########################################################################################
# SEASONALITY TABLE
##########################################################################################
#' @title Compute the groups of a seasonality analysis as a table
#' @description Computes the table behind the CSV button of the Seasonality tab.
#' @param analysis result of [compute_seasonality_analysis()]
#' @return the `groups` of the analysis, with the period in front and the group column named
#'   after the period, such as `month`
#' @keywords internal
#' @examples
#' # a coin of 3 years, with random daily returns
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2023-01-01") + 0:1095,
#'   close = 100 * exp(cumsum(stats::rnorm(1096, sd = 0.03)))
#' )
#' golemcrypto:::compute_seasonality_groups(
#'   analysis = compute_seasonality_analysis(
#'     history = history,
#'     period = "month"
#'   )
#' )
compute_seasonality_groups <- function(analysis) {
  groups <- analysis$groups
  names(groups)[1] <- gsub(" ", "_", tolower(seasonality_periods[[analysis$period]]$group))
  return(groups)
}
