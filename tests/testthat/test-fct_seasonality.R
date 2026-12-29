# a coin with a close every day from `from`
daily <- function(close, from = "2024-01-01") {
  data.frame(name_symbol = "Alpha (A)", timestamp = as.Date(from) + seq_along(close) - 1, close = close)
}

# a coin whose return on day k, from 2 January 2024, is returns[k]
with_returns <- function(returns) daily(100 * cumprod(c(1, 1 + returns / 100)))

test_that("compute_iso_week() and compute_period_bounds() follow ISO 8601 weeks, Monday to Sunday", {
  expect_equal(compute_iso_week(as.Date(c("2021-01-03", "2021-01-04", "2024-01-01", "2024-12-30", "2026-12-31"))), c(53, 1, 1, 1, 53))
  weeks <- compute_period_bounds(as.Date(c("2024-02-14", "2024-02-29", "2024-12-31")), "week")
  expect_equal(weeks$start, as.Date(c("2024-02-12", "2024-02-26", "2024-12-30")))
  expect_equal(weeks$end, weeks$start + 6)
  months <- compute_period_bounds(as.Date(c("2024-02-14", "2024-12-31")), "month")
  expect_equal(months$start, as.Date(c("2024-02-01", "2024-12-01")))
  expect_equal(months$end, as.Date(c("2024-02-29", "2024-12-31")))
})

test_that("compute_seasonal_returns() keeps the complete periods with one before them", {
  # 1 January to 10 May 2024: January has no month before it and May has not ended
  history <- daily(seq(100, by = 1, length.out = 131))
  months <- compute_seasonal_returns(history, "month")
  expect_equal(as.character(months$group), c("Feb", "Mar", "Apr"))
  expect_equal(levels(months$group), month.abb)
  expect_equal(months$start, as.Date(c("2024-02-01", "2024-03-01", "2024-04-01")))
  expect_equal(months$return_pct, (c(159, 190, 220) / c(130, 159, 190) - 1) * 100)
  # 2 January 2024 was a Tuesday
  days <- compute_seasonal_returns(history, "day")
  expect_equal(nrow(days), 130)
  expect_equal(as.character(days$group[1:2]), c("Tuesday", "Wednesday"))
  expect_equal(days$return_pct[1], 1)
  # 1 January 2024 was the Monday of week 1, and 10 May a Friday, in the week after the last complete one
  weeks <- compute_seasonal_returns(history, "week")
  expect_equal(as.integer(as.character(weeks$group)), 2:18)
  expect_equal(max(weeks$end), as.Date("2024-05-05"))
})

test_that("compute_seasonal_returns() leaves out the periods next to missing days, and sorts the history", {
  history <- daily(seq(100, by = 1, length.out = 10))[-5, ]
  days <- compute_seasonal_returns(history[c(9, 1:8), ], "day")
  # neither 5 January, which is missing, nor 6 January, which has no close the day before
  expect_false(any(days$start %in% as.Date(c("2024-01-05", "2024-01-06"))))
  expect_equal(nrow(days), 7)
  expect_false(is.unsorted(days$start))
})

test_that("compute_seasonal_returns() puts the years in the 4-year cycle of the halvings", {
  ends <- as.Date(paste0(2015:2021, "-12-31"))
  years <- compute_seasonal_returns(data.frame(timestamp = ends, close = c(1, 2, 4, 2, 1, 3, 9)), "year")
  expect_equal(
    as.character(years$group),
    c("Halving year", "Halving + 1", "Halving + 2", "Halving + 3", "Halving year", "Halving + 1")
  )
  expect_equal(years$return_pct, c(100, 100, -50, -50, 200, 200))
  expect_error(compute_seasonal_returns(daily(1:3), "decade"))
  expect_error(compute_seasonal_returns(history, "day"), "coins")
})

test_that("compute_seasonality_analysis() sums up each group and finds a real difference", {
  # 2 January to 10 March 2024: Mondays rise by 10%, the other days fall by 1%
  monday <- as.POSIXlt(as.Date("2024-01-02") + 0:68)$wday == 1
  analysis <- compute_seasonality_analysis(with_returns(ifelse(monday, 10, -1)), "day")
  groups <- analysis$groups
  expect_equal(as.character(groups$group), weekday_names)
  expect_equal(groups$returns, c(9, rep(10, 6)))
  expect_equal(groups$mean_pct, c(10, rep(-1, 6)))
  expect_equal(groups$median_pct, c(10, rep(-1, 6)))
  expect_equal(groups$up_pct, c(100, rep(0, 6)))
  expect_equal(c(groups$best_pct[1], groups$worst_pct[2]), c(10, -1))
  expect_equal(analysis$all$returns, 69)
  expect_lt(analysis$p_value, 0.001)
  text <- generate_seasonality_text(analysis)
  expect_match(text$groups$headline, "Best day: Monday, mean +10.00%", fixed = TRUE)
  expect_match(text$groups$points[1], "Monday: mean +10.00%, median +10.00%, up 9 of 9 times (100%).", fixed = TRUE)
  expect_match(text$chance$headline, "differ by more than chance usually gives (p < 0.001)", fixed = TRUE)
})

test_that("compute_seasonality_analysis() finds no difference where every day gets the same returns", {
  # 35 days: as 5 and 7 have no common factor, each day of the week gets each of the 5 returns
  # once (returns that binary fractions hold exactly, so that the ties stay ties)
  analysis <- compute_seasonality_analysis(with_returns(c(100, 50, 0, -50, -25)[(1:35 - 1) %% 5 + 1]), "day")
  expect_equal(analysis$groups$mean_pct, rep(15, 7))
  expect_equal(analysis$p_value, 1)
  expect_match(generate_seasonality_text(analysis)$chance$headline, "could well be chance (p = 1)", fixed = TRUE)
  # returns that are all the same do not break the test
  expect_equal(compute_seasonality_analysis(daily(rep(100, 20)), "day")$p_value, 1)
})

test_that("compute_seasonality_analysis() needs a complete period, and says when it cannot test", {
  expect_null(compute_seasonality_analysis(daily(1:20), "month"))
  # January and February 2024: one return, of February
  analysis <- compute_seasonality_analysis(daily(seq(100, by = 1, length.out = 60)), "month")
  expect_equal(nrow(analysis$groups), 1)
  expect_true(is.na(analysis$p_value))
  text <- generate_seasonality_text(analysis)
  expect_match(text$groups$headline, "Only February so far", fixed = TRUE)
  expect_equal(text$chance$headline, "Too few months to test")
})

test_that("the best and the worst leave out groups with few returns, such as week 53", {
  analysis <- compute_seasonality_analysis(garch_history(2000, seed = 2), "week")
  expect_true("53" %in% analysis$groups$group)
  analysis$groups$mean_pct[analysis$groups$group == "53"] <- 1000
  text <- generate_seasonality_text(analysis)$groups
  expect_no_match(text$headline, "week 53")
  expect_match(text$points, "Left out of the best and the worst, with fewer than half the returns of the others: week 53", fixed = TRUE, all = FALSE)
})

test_that("compute_seasonality_groups() names the group column after the period", {
  analysis <- compute_seasonality_analysis(garch_history(800), "month")
  csv <- compute_seasonality_groups(analysis)
  expect_equal(names(csv), c("month", "returns", "mean_pct", "median_pct", "up_pct", "best_pct", "worst_pct"))
  expect_equal(as.character(csv$month), month.abb)
})

test_that("compute_period_bounds() splits the year into May to October and November to April", {
  halves <- compute_period_bounds(as.Date(c("2024-01-15", "2024-05-01", "2024-10-31", "2024-11-01", "2024-12-31")), "half")
  expect_equal(halves$start, as.Date(c("2023-11-01", "2024-05-01", "2024-05-01", "2024-11-01", "2024-11-01")))
  expect_equal(halves$end, as.Date(c("2024-04-30", "2024-10-31", "2024-10-31", "2025-04-30", "2025-04-30")))
})

test_that("compute_effect_days() finds the turn of the month and the Santa rally on the calendar", {
  days <- as.Date("2024-01-28") + 0:35
  turn <- days[compute_effect_days(days, "turn") == "Turn of the month"]
  # 2024 is a leap year, so 29 February is the last day of its month
  expect_equal(turn, as.Date(c(
    "2024-01-31", "2024-02-01", "2024-02-02", "2024-02-03", "2024-02-29", "2024-03-01", "2024-03-02", "2024-03-03"
  )))
  expect_equal(levels(compute_effect_days(days, "turn")), c("Turn of the month", "Rest of the month"))
  holidays <- as.Date("2024-12-20") + 0:20
  expect_equal(
    holidays[compute_effect_days(holidays, "santa") == "Santa rally"],
    as.Date(c("2024-12-27", "2024-12-28", "2024-12-29", "2024-12-30", "2024-12-31", "2025-01-01", "2025-01-02"))
  )
})

test_that("the calendar effects of days compare the days of the effect with the rest", {
  long <- garch_history(1500, seed = 3)
  days <- compute_seasonal_returns(long, "day")
  for (period in c("turn", "santa")) {
    returns <- compute_seasonal_returns(long, period)
    expect_equal(returns$return_pct, days$return_pct, label = period)
    expect_equal(nlevels(returns$group), 2, label = period)
  }
  turn <- compute_seasonality_analysis(long, "turn")
  expect_equal(turn$groups$returns[1], sum(as.POSIXlt(days$start)$mday <= 3 | as.POSIXlt(days$start + 1)$mday == 1))
  text <- generate_seasonality_text(turn)
  expect_match(text$groups$headline, "^Turn of the month: mean [+−-][0-9.]+% a day; rest of the month: ")
  expect_match(text$groups$points, "last day of a month and the first 3 of the next", fixed = TRUE, all = FALSE)
  expect_match(text$chance$points, "The effect got its name in the stock market", fixed = TRUE, all = FALSE)
  expect_false(is.na(turn$p_value))
  expect_equal(names(compute_seasonality_groups(turn))[1], "days")
})

test_that("Sell in May compares the halves of the year", {
  long <- garch_history(1500, seed = 4)
  returns <- compute_seasonal_returns(long, "half")
  expect_equal(levels(returns$group), c("May to October", "November to April"))
  # the first half, from November 2021, has no close before it
  expect_equal(returns$start[1], as.Date("2022-05-01"))
  expect_true(all(returns$start[-1] == returns$end[-nrow(returns)] + 1))
  close_on <- function(day) long$close[long$timestamp == day]
  expect_equal(returns$return_pct[1], (close_on(as.Date("2022-10-31")) / close_on(as.Date("2022-04-30")) - 1) * 100)
  text <- generate_seasonality_text(compute_seasonality_analysis(long, "half"))
  expect_match(text$groups$headline, "a half-year; November to April:", fixed = TRUE)
})
