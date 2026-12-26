##########################################################################################
# REFRESH INTERVAL OF THE LISTINGS
##########################################################################################
#' @title Set the minutes between downloads of the market listings
#' @description Sets how long the market listings are reused before they are downloaded again.
#' @noRd
#' @examples
#' \dontrun{
#' refresh_minutes
#' }
refresh_minutes <- 10
##########################################################################################
# AGE OF A KEPT HISTORY
##########################################################################################
#' @title Set the minutes before a kept history is updated
#' @description Sets how old a kept price history gets before it is brought up to date.
#' @noRd
#' @examples
#' \dontrun{
#' history_minutes
#' }
history_minutes <- 60
##########################################################################################
# AGE OF THE LIST OF COINS
##########################################################################################
#' @title Set the minutes the list of coins is reused
#' @description Sets how long the kept list of coins is used before it is downloaded again.
#' @noRd
#' @examples
#' \dontrun{
#' coins_minutes
#' }
coins_minutes <- 24 * 60
##########################################################################################
# CACHE OF THE LISTINGS
##########################################################################################
#' @title Hold the cache of the market listings
#' @description Holds the listings, shared by all sessions and app runs in the same R
#'   process, so the API is called at most once per refresh interval.
#' @noRd
#' @examples
#' \dontrun{
#' ls(listings_cache)
#' }
listings_cache <- new.env(parent = emptyenv())
##########################################################################################
# CACHE FOLDER
##########################################################################################
#' @title Hold the folder and object of the disk cache
#' @description Holds the folder and the cache object that `get_disk_cache()` creates.
#' @noRd
#' @examples
#' \dontrun{
#' ls(disk)
#' }
disk <- new.env(parent = emptyenv())
##########################################################################################
# DISK CACHE
##########################################################################################
#' @title Get the downloads kept between R sessions
#' @description Gets the cache that keeps the price histories and the list of coins on disk.
#' @details The downloads survive R restarts: by default they are in the cache folder of the
#'   package from [tools::R_user_dir()], or in the folder set with
#'   `options(crypto.cache_dir = )`. Delete the folder to start over.
#' @return [cachem::cache_disk()] object
#' @keywords internal
#' @examples
#' old <- options(crypto.cache_dir = tempfile("crypto-cache-"))
#' golemcrypto:::get_disk_cache()$keys()
#' options(old)
get_disk_cache <- function() {
  dir <- getOption("crypto.cache_dir", tools::R_user_dir("crypto", which = "cache"))
  if (!identical(disk$dir, dir)) {
    disk$cache <- cachem::cache_disk(dir, max_size = 200 * 1024^2)
    disk$dir <- dir
  }
  result <- disk$cache
  return(result)
}
##########################################################################################
# API KEY
##########################################################################################
#' @title Set up the 'CoinMarketCap' API key
#' @description Checks that there is a key and passes it to 'coinmarketcapr', which also sets
#'   the address of the API.
#' @param api_key 'CoinMarketCap' API key, by default the `COINMARKETCAP_APIKEY` environment
#'   variable
#' @return the key, invisibly
#' @keywords internal
#' @examples
#' # stops with a message when there is no key
#' try(golemcrypto:::set_api_key())
set_api_key <- function(api_key = Sys.getenv("COINMARKETCAP_APIKEY")) {
  if (!nzchar(api_key)) {
    stop(
      "A CoinMarketCap API key is needed. Set COINMARKETCAP_APIKEY in your ",
      ".Renviron or pass it as api_key, see the README.",
      call. = FALSE
    )
  }
  coinmarketcapr::setup(api_key = api_key)
  return(invisible(api_key))
}
##########################################################################################
# COIN LABELS
##########################################################################################
#' @title Generate labels of coins as "Name (SYMBOL)"
#' @description Generates labels of coins with their name and symbol, as they are identified throughout the
#'   package.
#' @details The label is used in the arguments of [get_history()], and in the pickers, tables
#'   and plots of the app.
#' @param coins data frame with `name` and `symbol` columns
#' @return character vector with one label per row of `coins`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_coin_labels(coins = data.frame(
#'   name = c("Bitcoin", "Ethereum"),
#'   symbol = c("BTC", "ETH")
#' ))
generate_coin_labels <- function(coins) {
  result <- paste0(coins$name, " (", coins$symbol, ")")
  return(result)
}
##########################################################################################
# LIST OF COINS
##########################################################################################
#' @title List the active coins
#' @description Downloads the list of the active coins tracked by 'CoinMarketCap' and keeps it
#'   on disk for a day (see [get_disk_cache()]).
#' @details When the download fails, the kept list is used. The `name_symbol` column of the
#'   result holds the labels, such as "Bitcoin (BTC)", that pick coins in [get_history()].
#' @return [crypto2::crypto_list()] data frame, with a `name_symbol` column
#' @export
#' @examples
#' # the download needs an internet connection
#' coins <- try(get_coins())
#' if (!inherits(coins, "try-error")) head(coins$name_symbol)
get_coins <- function() {
  kept <- get_disk_cache()$get("coins")
  if (!cachem::is.key_missing(kept) && compute_minutes_since(time = kept$time) < coins_minutes) {
    return(kept$coins)
  }
  coins <- tryCatch(crypto2::crypto_list(only_active = TRUE, add_untracked = FALSE), error = function(e) {
    if (cachem::is.key_missing(kept)) {
      stop(e)
    }
    message("crypto_list failed, using the list of coins kept on ", format(kept$time, "%Y-%m-%d"), ": ", conditionMessage(e))
    NULL
  })
  if (is.null(coins)) {
    return(kept$coins)
  }
  coins$name_symbol <- generate_coin_labels(coins = coins)
  get_disk_cache()$set("coins", list(coins = coins, time = Sys.time()))
  return(coins)
}
##########################################################################################
# FETCH LISTINGS
##########################################################################################
#' @title Download the latest market listings
#' @description Calls the 'CoinMarketCap' API with the key from [set_api_key()].
#' @return data frame with one row per coin, sorted by market cap, with a `name_symbol` label
#'   and the USD price, volume, price change, market cap and dominance columns shown in the
#'   app
#' @keywords internal
#' @examples
#' # needs an API key and an internet connection
#' listings <- try(golemcrypto:::fetch_listings())
#' if (!inherits(listings, "try-error")) head(listings)
fetch_listings <- function() {
  set_api_key()
  listings <- coinmarketcapr::get_crypto_listings(currency = "USD", latest = TRUE)
  listings <- listings[order(-listings$USD_market_cap), ]
  listings$name_symbol <- generate_coin_labels(coins = listings)
  result <- listings[, c(
    "name_symbol", "USD_price", "USD_volume_24h", "USD_volume_change_24h",
    "USD_percent_change_24h", "USD_percent_change_7d", "USD_percent_change_30d",
    "USD_percent_change_60d", "USD_percent_change_90d", "USD_market_cap",
    "USD_market_cap_dominance", "USD_fully_diluted_market_cap", "USD_last_updated"
  )]
  return(result)
}
##########################################################################################
# KEY INFORMATION
##########################################################################################
#' @title Get the information of the API key from 'CoinMarketCap'
#' @description Gets from the key/info endpoint, which uses no credits, the plan of the key
#'   from [set_api_key()] and the credits it has used and has left.
#' @return answer as a list with `status` and, for a valid key, `data`, or `NULL` when
#'   'CoinMarketCap' cannot be reached
#' @keywords internal
#' @examples
#' # needs an internet connection; without a valid key the answer has no data
#' try(golemcrypto:::get_key_info()$data$usage$current_month)
get_key_info <- function() {
  handle <- curl::new_handle(timeout = 10)
  curl::handle_setheaders(handle, "X-CMC_PRO_API_KEY" = Sys.getenv("COINMARKETCAP_APIKEY"))
  result <- tryCatch(
    jsonlite::fromJSON(rawToChar(curl::curl_fetch_memory("https://pro-api.coinmarketcap.com/v1/key/info", handle = handle)$content)),
    error = function(e) NULL
  )
  return(result)
}
##########################################################################################
# LISTINGS PROBLEM
##########################################################################################
#' @title Generate the reason why the market listings cannot be downloaded
#' @description Generates the text that tells the visitors of the app when the API key has used up its credits for the
#'   month or the day, and when the limit resets.
#' @details For any other failure, it says that the download is tried again in 10 minutes.
#' @param info answer of [get_key_info()]
#' @return character string for the visitors of the app
#' @keywords internal
#' @examples
#' info <- list(
#'   status = list(error_code = 0),
#'   data = list(
#'     plan = list(
#'       credit_limit_monthly_reset_timestamp = "2026-11-01T00:00:00.000Z"
#'     ),
#'     usage = list(current_month = list(credits_left = 0))
#'   )
#' )
#' golemcrypto:::generate_listings_problem(info = info)
generate_listings_problem <- function(info = get_key_info()) {
  usage <- info$data$usage
  # 'CoinMarketCap' answers a key over its monthly limit with 1010 and over its daily limit with 1009
  code <- as.character(info$status$error_code)
  if (isTRUE(usage$current_month$credits_left <= 0) || identical(code, "1010")) {
    stamp <- info$data$plan$credit_limit_monthly_reset_timestamp
    reset <- if (is.character(stamp)) as.POSIXct(stamp, tz = "UTC", format = "%Y-%m-%dT%H:%M:%OS") else NA
    when <- if (is.na(reset)) {
      "next month"
    } else {
      paste0("on ", as.integer(format(reset, "%d")), " ", month.name[as.integer(format(reset, "%m"))], format(reset, " %Y at %H:%M UTC"))
    }
    result <- paste0(
      "The app has reached its monthly limit of CoinMarketCap requests, so the market data ",
      "cannot be downloaded until the limit resets ", when, ". Please come back then."
    )
  } else if (isTRUE(usage$current_day$credits_left <= 0) || identical(code, "1009")) {
    result <- paste0(
      "The app has reached its daily limit of CoinMarketCap requests, so the market data ",
      "cannot be downloaded until the limit resets at 00:00 UTC. Please come back then."
    )
  } else {
    result <- paste0(
      "The market data cannot be downloaded from CoinMarketCap right now. ",
      "The app tries again every ", refresh_minutes, " minutes."
    )
  }
  return(result)
}
##########################################################################################
# MARKET LISTINGS
##########################################################################################
#' @title Get the latest market listings
#' @description Returns the listings of the coins by market cap, with their price, volume,
#'   price changes from 24 hours to 90 days, market cap and dominance in USD.
#' @details The listings are downloaded again when they are older than 10 minutes, and the
#'   download is shared by all sessions and app runs in the same R process, so the API is
#'   called at most once in that time.
#'
#'   The listings need a 'CoinMarketCap' API key in the `COINMARKETCAP_APIKEY` environment
#'   variable, see the README. A failed download, for example when the key has used up its
#'   credits, is tried again after 10 minutes. Until then the previous listings and their
#'   time are kept, so the time stays truthful, and `problem` tells the visitors of the app
#'   why, see [generate_listings_problem()].
#' @return list with `data`, a data frame with one row per coin sorted by market cap, and
#'   `time`, when it was downloaded (both `NULL` until a download works), and `problem`,
#'   `NULL` when the last download worked and otherwise a sentence on why it failed
#' @export
#' @examples
#' # without a working key the listings stay empty and `problem` says why
#' listings <- get_listings()
#' listings$time
#' head(listings$data)
get_listings <- function() {
  if (is.null(listings_cache$tried) || compute_minutes_since(time = listings_cache$tried) >= refresh_minutes) {
    listings_cache$tried <- Sys.time()
    listings <- tryCatch(fetch_listings(), error = function(e) {
      message("get_crypto_listings failed: ", conditionMessage(e))
      NULL
    })
    if (is.null(listings)) {
      listings_cache$problem <- generate_listings_problem()
    } else {
      listings_cache$data <- listings
      listings_cache$time <- Sys.time()
      listings_cache$problem <- NULL
    }
  }
  result <- list(data = listings_cache$data, time = listings_cache$time, problem = listings_cache$problem)
  return(result)
}
##########################################################################################
# DOWNLOAD HISTORY
##########################################################################################
#' @title Download the daily price history of a coin
#' @description Downloads the daily USD prices with [crypto2::crypto_history()], in requests
#'   of 400 days.
#' @details A failed download is reported as a message instead of an error.
#' @param coin one row of [get_coins()]
#' @param start_date date of the first day to download
#' @return price history of the coin, as described in [get_history()], or `NULL` when nothing
#'   could be downloaded
#' @keywords internal
#' @examples
#' # the download needs an internet connection
#' coins <- try(get_coins())
#' if (!inherits(coins, "try-error")) {
#'   golemcrypto:::download_history(
#'     coin = coins[coins$name_symbol == "Bitcoin (BTC)", ],
#'     start_date = Sys.Date() - 30
#'   )
#' }
download_history <- function(coin, start_date) {
  result <- tryCatch(
    {
      history <- crypto2::crypto_history(
        coin_list = coin,
        convert = "USD",
        limit = NULL,
        start_date = format(start_date, "%Y%m%d")
      )
      if (is.null(history) || nrow(history) == 0) {
        return(NULL)
      }
      history <- as.data.frame(history)
      history$timestamp <- as.Date(as.character(history$timestamp))
      history$name_symbol <- generate_coin_labels(coins = history)
      # 'CoinMarketCap' sends up to 400 days ending at the end of each request,
      # so the last request of crypto2 repeats days of the one before
      history <- history[!duplicated(history$timestamp), ]
      history[order(history$timestamp), ]
    },
    error = function(e) {
      message("crypto_history failed: ", conditionMessage(e))
      NULL
    }
  )
  return(result)
}
##########################################################################################
# MISSING DAYS
##########################################################################################
#' @title Check a price history for missing days
#' @description Checks whether a day is missing between the first and the last day of any
#'   coin.
#' @details When 'CoinMarketCap' blocks the same request twice, crypto2 leaves its 400 days
#'   out of the download, which shows as a gap in the dates of a coin.
#' @param history price history from [download_history()], sorted by coin and date
#' @return `TRUE` when a day is missing between the first and the last day of any coin
#' @keywords internal
#' @examples
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date(c("2024-01-01", "2024-01-02", "2024-01-05"))
#' )
#' golemcrypto:::has_gaps(history = history)
has_gaps <- function(history) {
  result <- any(tapply(history$timestamp, history$name_symbol, function(dates) any(diff(dates) > 1)))
  return(result)
}
##########################################################################################
# KEEP HISTORY
##########################################################################################
#' @title Keep a downloaded price history on disk
#' @description Keeps a downloaded price history in the disk cache.
#' @details A history with missing days (see [has_gaps()]) is returned but not kept, so the
#'   next call downloads it again.
#' @param key key of the coin in [get_disk_cache()]
#' @param history price history of the coin, or `NULL` when the download failed
#' @param from date of the first day asked for, which can be earlier than the first day of the
#'   coin
#' @return list with the `history`, `from` and the `time` of the download, or `NULL` when
#'   `history` is `NULL`
#' @keywords internal
#' @examples
#' # a history with a few days, kept in a temporary cache
#' old <- options(crypto.cache_dir = tempfile("crypto-cache-"))
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2024-01-01") + 0:2,
#'   close = c(10, 11, 12)
#' )
#' golemcrypto:::keep_history(
#'   key = "history_1",
#'   history = history,
#'   from = as.Date("2024-01-01")
#' )
#' options(old)
keep_history <- function(key, history, from) {
  if (is.null(history)) {
    return(NULL)
  }
  kept <- list(history = history, from = from, time = Sys.time())
  if (has_gaps(history = history)) {
    message("crypto_history left days out, the download is not kept")
  } else {
    get_disk_cache()$set(key, kept)
  }
  return(kept)
}
##########################################################################################
# HISTORY OF ONE COIN
##########################################################################################
#' @title Get the kept price history of one coin
#' @description Gets the price history of one coin from the disk cache and brings it up to
#'   date.
#' @details The first call downloads the history from `start_date` and keeps it on disk (see
#'   [get_disk_cache()]). Later calls use the kept history, and once it is more than an hour old
#'   download only the days since its last day, because past days do not change: one request
#'   instead of one per 400 days. A history kept from a later day than `start_date` is
#'   downloaded again in full, and when bringing it up to date fails, the kept history is used.
#' @param coin one row of [get_coins()]
#' @param start_date date of the first day needed
#' @return price history of the coin from `start_date`, or `NULL` when it could not be
#'   downloaded
#' @keywords internal
#' @examples
#' # the download needs an internet connection
#' coins <- try(get_coins())
#' if (!inherits(coins, "try-error")) {
#'   golemcrypto:::get_coin_history(
#'     coin = coins[coins$name_symbol == "Bitcoin (BTC)", ],
#'     start_date = Sys.Date() - 30
#'   )
#' }
get_coin_history <- function(coin, start_date) {
  key <- paste0("history_", coin$id)
  kept <- get_disk_cache()$get(key)
  if (cachem::is.key_missing(kept) || kept$from > start_date) {
    kept <- keep_history(key = key, history = download_history(coin = coin, start_date = start_date), from = start_date)
  } else if (compute_minutes_since(time = kept$time) >= history_minutes) {
    # the last kept day is downloaded again, as it may have been incomplete
    recent <- download_history(coin = coin, start_date = max(kept$history$timestamp) - 1)
    if (!is.null(recent)) {
      older <- kept$history[kept$history$timestamp < min(recent$timestamp), ]
      kept <- keep_history(key = key, history = rbind(older, recent), from = kept$from)
    }
  }
  if (is.null(kept)) {
    return(NULL)
  }
  history <- kept$history[kept$history$timestamp >= start_date, ]
  # histories kept by earlier versions can still have repeated days
  result <- history[!duplicated(history$timestamp), ]
  return(result)
}
##########################################################################################
# PRICE HISTORY
##########################################################################################
#' @title Get the daily price history of coins
#' @description Returns the daily USD prices of one or more coins from 'CoinMarketCap'.
#' @details Each coin's history is kept on disk between R sessions, and once it is more than
#'   an hour old only the days since its last day are downloaded, so calls are fast and stay
#'   below the request limit of 'CoinMarketCap'. When that limit is hit, crypto2 waits a
#'   minute and tries again.
#' @param labels character vector of coin labels, such as "Bitcoin (BTC)", from the
#'   `name_symbol` column of [get_coins()]
#' @param start_date date of the first day to get, a year ago by default
#' @param coins data frame of coins from [get_coins()], to look the labels up
#' @return data frame with one row per coin and day, sorted by coin and date, with the
#'   `open`, `high`, `low`, `close` and `volume` columns, `timestamp` as a Date and the
#'   `name_symbol` label; labels that match no coin are left out with a message, and `NULL`
#'   is returned when no label matches or nothing could be downloaded
#' @export
#' @examples
#' # the downloads need an internet connection, and can take a minute
#' btc <- try(get_history(
#'   labels = "Bitcoin (BTC)",
#'   start_date = Sys.Date() - 30
#' ))
#' if (is.data.frame(btc)) plot_timeseries(history = btc)
#'
#' history <- try(get_history(
#'   labels = c("Bitcoin (BTC)", "Ethereum (ETH)"),
#'   start_date = Sys.Date() - 30
#' ))
#' if (is.data.frame(history)) {
#'   plot_compare(prices = compute_normalized_prices(history = history))
#' }
get_history <- function(labels, start_date = Sys.Date() - 365, coins = get_coins()) {
  unknown <- setdiff(labels, coins$name_symbol)
  if (length(unknown) > 0) {
    message("No coin is labeled ", paste0("\"", unknown, "\"", collapse = ", "), ", see get_coins()$name_symbol")
  }
  matched <- coins[match(unique(labels), coins$name_symbol, nomatch = 0), ]
  history <- do.call(rbind, lapply(seq_len(nrow(matched)), function(i) get_coin_history(coin = matched[i, ], start_date = start_date)))
  if (is.null(history) || nrow(history) == 0) {
    return(NULL)
  }
  history <- history[order(history$name_symbol, history$timestamp), ]
  rownames(history) <- NULL
  return(history)
}
