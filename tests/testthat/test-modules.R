light <- reactive("light")

test_that("the timeseries module reports a coin it cannot download", {
  testServer(mod_timeseries_server, args = list(coins = coins, dark_mode = light), {
    expect_message(session$setInputs(coin = "Unknown (X)"), "No coin is labeled")
    expect_error(output$plot, "Data not available for this coin")
    expect_error(output$csv)
    expect_null(session$getReturned()())
  })
})

test_that("the compare module waits for the coin selection, then reports missing data", {
  testServer(mod_compare_server, args = list(coins = coins, dark_mode = light), {
    expect_message(
      {
        session$setInputs(coins = "Unknown (X)", start = as.Date("2024-01-01"))
        session$elapse(2000)
      },
      "No coin is labeled"
    )
    expect_error(output$plot, "Data not available for the selected coins")
  })
})

test_that("the top 100 and treemap modules show the listings and when they were downloaded", {
  downloaded <- reactive(list(data = listings, time = as.POSIXct("2024-03-31 14:32")))
  testServer(mod_top100_server, args = list(listings = downloaded), {
    expect_equal(output$updated, "Data: CoinMarketCap, updated 14:32")
    expect_no_error(output$table)
  })
  testServer(mod_treemap_server, args = list(listings = downloaded, dark_mode = light), {
    expect_equal(output$updated, "Data: CoinMarketCap, updated 14:32")
    expect_no_error(output$plot)
  })
})

test_that("the top 100 and treemap modules say why the listings are missing", {
  problem <- "The app has reached its monthly limit of CoinMarketCap requests"
  unavailable <- reactive(list(data = NULL, time = NULL, problem = problem))
  testServer(mod_top100_server, args = list(listings = unavailable), {
    expect_equal(output$updated, "")
    expect_error(output$table, problem)
    expect_error(output$csv)
  })
  testServer(mod_treemap_server, args = list(listings = unavailable, dark_mode = light), {
    expect_equal(output$updated, "")
    expect_error(output$plot, problem)
    expect_error(output$csv)
  })
  # listings downloaded before the problem stay, with the problem after their time
  kept <- reactive(list(data = listings, time = as.POSIXct("2024-03-31 14:32"), problem = problem))
  testServer(mod_top100_server, args = list(listings = kept), {
    expect_equal(output$updated, paste0("Data: CoinMarketCap, updated 14:32. ", problem))
    expect_no_error(output$table)
  })
})

test_that("generate_file_stem() turns a coin label into a file name", {
  expect_equal(generate_file_stem("Bitcoin (BTC)"), "bitcoin-btc")
  expect_equal(generate_file_stem("Gram (prev. Toncoin) (GRAM)"), "gram-prev-toncoin-gram")
})

test_that("the timeseries and compare CSV downloads hold the prices", {
  local_mocked_bindings(get_history = function(labels, start_date, coins) {
    history[history$name_symbol %in% labels, ]
  })
  testServer(mod_timeseries_server, args = list(coins = coins, dark_mode = light), {
    session$setInputs(coin = "Alpha (A)")
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("date", "name_symbol", "open", "high", "low", "close", "volume"))
    expect_equal(csv$date, c("2024-01-31", "2024-02-29", "2024-03-01", "2024-03-31"))
  })
  testServer(mod_compare_server, args = list(coins = coins, dark_mode = light), {
    session$setInputs(coins = c("Alpha (A)", "Beta (B)"), start = as.Date("2024-01-01"))
    session$elapse(2000)
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("date", "name_symbol", "close", "index"))
    expect_equal(csv$index[csv$date == "2024-02-29"], c(100, 100))
    # relative to Beta: Alpha's line, and its ratio to Beta
    session$setInputs(base = "Beta (B)")
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("date", "name_symbol", "close", "index", "base", "relative"))
    expect_equal(unique(csv$name_symbol), "Alpha (A)")
    # 31 March: Alpha at 110 (121 / 110), Beta at 50 (25 / 50)
    expect_equal(csv$relative[csv$date == "2024-03-31"], 110 / 50 * 100)
    expect_no_error(output$plot)
    # a base that is no longer selected is dropped
    session$setInputs(coins = "Alpha (A)")
    session$elapse(2000)
    expect_equal(names(utils::read.csv(output$csv)), c("date", "name_symbol", "close", "index"))
  })
})

test_that("the top 100 and treemap CSV downloads hold the listings", {
  # inside testServer() `listings` is the module's argument, so the fixture gets another name
  rows <- listings
  downloaded <- reactive(list(data = rows, time = as.POSIXct("2024-03-31 14:32")))
  testServer(mod_top100_server, args = list(listings = downloaded), {
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), gsub("USD_|percent_", "", names(rows)))
    expect_equal(csv$name_symbol, rows$name_symbol)
    expect_equal(csv$price, rows$USD_price)
  })
  testServer(mod_treemap_server, args = list(listings = downloaded, dark_mode = light), {
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("name_symbol", "market_cap", "change_24h"))
    expect_equal(csv$change_24h, rows$USD_percent_change_24h)
  })
})

test_that("the returns calendar CSV has a year column and one column per month", {
  alpha <- history[history$name_symbol == "Alpha (A)", ]
  testServer(mod_returns_calendar_server, args = list(history = reactive(alpha), dark_mode = light), {
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("year", month.abb))
    expect_equal(csv$year, 2024)
    expect_equal(c(csv$Jan, csv$Feb, csv$Mar), c(NA, 10, 10))
  })
})

test_that("the returns calendar needs at least two months of history", {
  alpha <- history[history$name_symbol == "Alpha (A)", ]
  testServer(mod_returns_calendar_server, args = list(history = reactive(alpha), dark_mode = light), {
    expect_no_error(output$plot)
  })
  testServer(mod_returns_calendar_server, args = list(history = reactive(alpha[1, ]), dark_mode = light), {
    expect_error(output$plot, "Not enough history")
  })
})

test_that("the about tab explains every tab and every column of the top 100 table", {
  page <- htmltools::renderTags(mod_about_ui("about"))$html
  for (tab in c("Timeseries", "Compare", "Top 100", "Treemap", "Returns calendar", "Seasonality", "Volatility", "Drawdowns")) {
    expect_match(page, paste0(">", tab, "</h3>"), fixed = TRUE, label = tab)
  }
  for (column in setdiff(names(generate_listings_table(listings)$x$data), " ")) {
    expect_match(page, paste0("<code>", column, "</code>"), fixed = TRUE, label = column)
  }
  # the refresh intervals are filled in, and the example chart sits in the text
  expect_no_match(page, "{{", fixed = TRUE)
  expect_match(page, "id=\"about-example\"", fixed = TRUE)
  ids <- regmatches(page, gregexpr("id=\"[^\"]+\"", page))[[1]]
  expect_false(anyDuplicated(ids) > 0)
  testServer(mod_about_server, args = list(dark_mode = light), {
    expect_no_error(output$example)
  })
})

test_that("the volatility module explains and charts the selected coin", {
  long <- garch_history(800)
  testServer(mod_volatility_server, args = list(history = reactive(long), dark_mode = light), {
    expect_match(output$summary$html, "Volatility of the last 30 days")
    expect_match(output$summary$html, "Expected move on")
    expect_no_error(output$plot)
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c(
      "date", "close", "volume", "return_pct", "volume_ratio", "volatility_month", "garch_sigma", "garch_z", "garch_var",
      "forecast_sigma", "forecast_low", "forecast_low_50", "forecast_median", "forecast_high_50", "forecast_high"
    ))
    expect_equal(nrow(csv), 801 + 7)
    session$setInputs(month_days = "7", recent_days = "1")
    expect_match(output$summary$html, "Volatility of the last 7 days")
    expect_match(output$summary$html, "Last day, ")
    expect_no_error(output$plot)
  })
  short <- reactive(history[history$name_symbol == "Alpha (A)", ])
  testServer(mod_volatility_server, args = list(history = short, dark_mode = light), {
    expect_error(output$plot, "Not enough history")
  })
})

test_that("the drawdowns module explains, charts and lists the falls of the selected coin", {
  long <- garch_history(800)
  testServer(mod_drawdowns_server, args = list(history = reactive(long), dark_mode = light), {
    expect_match(output$summary$html, "from the all-time high|at an all-time high")
    expect_match(output$summary$html, "falls? of 20% or more")
    expect_no_error(output$plot)
    expect_no_error(output$table)
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv)[c(1, 6)], c("rank", "fall_pct"))
    expect_true(all(csv$fall_pct <= -20))
    session$setInputs(min_depth = "10")
    expect_gt(nrow(utils::read.csv(output$csv)), nrow(csv))
    session$setInputs(min_depth = "40")
    expect_true(all(utils::read.csv(output$csv)$fall_pct <= -40))
    expect_match(output$summary$html, "of 40% or more")
  })
  one_day <- reactive(history[history$name_symbol == "Alpha (A)", ][1, ])
  testServer(mod_drawdowns_server, args = list(history = one_day, dark_mode = light), {
    expect_error(output$plot, "Not enough history")
  })
})

test_that("the seasonality module explains, charts and lists the returns of the selected coin", {
  long <- garch_history(800)
  testServer(mod_seasonality_server, args = list(history = reactive(long), dark_mode = light), {
    expect_match(output$summary$html, "Best month")
    expect_match(output$summary$html, "Kruskal-Wallis")
    expect_no_error(output$plot)
    expect_no_error(output$table)
    csv <- utils::read.csv(output$csv)
    expect_equal(names(csv), c("month", "returns", "mean_pct", "median_pct", "up_pct", "best_pct", "worst_pct"))
    expect_equal(csv$month, month.abb)
    session$setInputs(period = "day")
    expect_match(output$summary$html, "Best day")
    expect_equal(utils::read.csv(output$csv)$day_of_the_week, weekday_names)
  })
  short <- reactive(history[history$name_symbol == "Alpha (A)", ])
  testServer(mod_seasonality_server, args = list(history = short, dark_mode = light), {
    session$setInputs(period = "year")
    expect_error(output$plot, "Not enough history: the returns need at least two complete years in a row")
  })
})

test_that("the drawdowns picker offers falls of 10%, 20%, 30%, 40% or 50% or more, 20% at first", {
  html <- as.character(mod_drawdowns_ui("drawdowns"))
  for (depth in c(10, 20, 30, 40, 50)) {
    expect_match(html, sprintf('<option value="%d"', depth), fixed = TRUE, label = depth)
  }
  expect_match(html, '<option value="20" selected>', fixed = TRUE)
})
