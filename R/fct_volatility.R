##########################################################################################
# DAYS IN A YEAR
##########################################################################################
#' @title Give the days in a year of crypto trading
#' @description Holds the number of days in a year of crypto trading: 365, as crypto trades
#' every day, not the about 252 trading days of shares.
#' @noRd
#' @examples
#' \dontrun{
#' year_days
#' }
year_days <- 365
##########################################################################################
# ROLLING WINDOWS
##########################################################################################
#' @title Compute rolling sums and standard deviations
#' @description Computes the sum and the standard deviation of right-aligned windows of a
#' vector.
#' @details The value of day \eqn{t} covers days \eqn{t - w + 1} to \eqn{t}, where \eqn{w}
#' is `width`, and the first `width - 1` days are `NA`. The sum is
#' \deqn{S_t = \sum_{i = t - w + 1}^{t} x_i}
#' and the standard deviation is the sample standard deviation of the window,
#' \deqn{s_t = \sqrt{\frac{1}{w - 1} \sum_{i = t - w + 1}^{t} (x_i - \bar{x}_t)^2}}
#' where \eqn{\bar{x}_t = S_t / w}. Both are computed from cumulative sums, so a long
#' history takes no time.
#' @param x numeric vector without `NA`
#' @param width number of days in each window
#' @return numeric vector as long as `x`
#' @keywords internal
#' @examples
#' golemcrypto:::compute_rolling_sum(x = 1:5, width = 2)
#' golemcrypto:::compute_rolling_sd(x = c(1, 3, 2, 5, 4), width = 3)
compute_rolling_sum <- function(x, width) {
  if (width > length(x)) {
    return(rep(NA_real_, length(x)))
  }
  total <- cumsum(c(0, x))
  result <- c(rep(NA_real_, width - 1), total[-(1:width)] - utils::head(total, -width))
  return(result)
}
#' @rdname compute_rolling_sum
#' @keywords internal
#' @examples
#' golemcrypto:::compute_rolling_sd(x = c(2, 4, 3, 8, 5, 6), width = 4)
compute_rolling_sd <- function(x, width) {
  # centered first, so the sums of squares stay small and exact enough
  x <- x - mean(x)
  mean_x <- compute_rolling_sum(x = x, width = width) / width
  variance <- (compute_rolling_sum(x = x^2, width = width) - width * mean_x^2) / (width - 1)
  result <- sqrt(pmax(variance, 0))
  return(result)
}
##########################################################################################
# SHIFT
##########################################################################################
#' @title Compute a vector shifted later by some days
#' @description Computes a vector shifted later by some days, filling the start with `NA`.
#' @details Day \eqn{t} holds the value of day \eqn{t - d}, where \eqn{d} is `days`:
#' \deqn{y_t = x_{t - d}}
#' @param x vector
#' @param days number of days
#' @return `x` without its last `days` values, after `days` `NA`s, so that day t holds the
#'   value of day t - days
#' @keywords internal
#' @examples
#' golemcrypto:::compute_lagged_values(x = 1:5, days = 2)
compute_lagged_values <- function(x, days) {
  result <- c(rep(NA, days), utils::head(x, -days))
  return(result)
}
##########################################################################################
# GARCH VARIANCE
##########################################################################################
#' @title Compute the conditional variance of a GARCH(1,1) model
#' @description Computes the variance the model expects for each day, which depends only on
#' the days before it.
#' @details The variance of day \eqn{t} is
#' \deqn{\sigma_t^2 = \omega + \alpha e_{t-1}^2 + \beta \sigma_{t-1}^2}
#' where \eqn{e_t} is the return of day \eqn{t} minus its mean, and \eqn{\sigma_1^2} is
#' `start`.
#' @param e numeric vector of the returns minus their mean
#' @param omega,alpha,beta parameters of the model
#' @param start variance of the first day
#' @return numeric vector of variances, as long as `e`
#' @export
#' @examples
#' compute_garch_variance(
#'   e = c(1, -2, 0.5, 3), omega = 0.1, alpha = 0.1, beta = 0.8,
#'   start = 2
#' )
compute_garch_variance <- function(e, omega, alpha, beta, start) {
  if (length(e) == 1) {
    return(start)
  }
  later <- stats::filter(omega + alpha * utils::head(e, -1)^2, beta, method = "recursive", init = start)
  result <- c(start, as.numeric(later))
  return(result)
}
##########################################################################################
# TAIL PROBABILITY
##########################################################################################
#' @title Compute the probability of a Student-t move at least this far from 0
#' @description Computes, for the Student-t distribution scaled to a variance of 1, as in
#' [compute_garch_fit()], the probability of a value as low as `z` when `z` is negative, or as high
#' as `z` when it is positive.
#' @details With \eqn{F_\nu} the distribution function of the Student-t distribution with
#' \eqn{\nu} degrees of freedom, the probability is
#' \deqn{p = F_\nu\left(-|z| \sqrt{\frac{\nu}{\nu - 2}}\right)}
#' @param z numeric vector of moves in standard deviations
#' @param nu degrees of freedom, above 2
#' @return numeric vector of probabilities
#' @keywords internal
#' @examples
#' golemcrypto:::compute_tail_probability(z = c(-4, 2), nu = 4)
compute_tail_probability <- function(z, nu) {
  result <- stats::pt(-abs(z) * sqrt(nu / (nu - 2)), nu)
  return(result)
}
##########################################################################################
# GARCH FIT
##########################################################################################
#' @title Fit a GARCH(1,1) model with Student-t errors
#' @description Fits the model of daily volatility most used in finance by maximum
#' likelihood with [stats::optim()].
#' @details A day's return is \eqn{\mu + \sigma_t z_t}, where \eqn{z_t} follows a
#' Student-t distribution with \eqn{\nu} degrees of freedom, scaled to a variance of 1, and
#' \eqn{\sigma_t^2} follows [compute_garch_variance()], started at the sample variance of the
#' returns. The parameters maximize the log-likelihood
#' \deqn{\ell = \sum_t \left[ \ln\Gamma\left(\frac{\nu + 1}{2}\right) -
#' \ln\Gamma\left(\frac{\nu}{2}\right) - \frac{1}{2}\ln\left(\pi (\nu - 2)\right) -
#' \frac{1}{2}\ln\sigma_t^2 - \frac{\nu + 1}{2}
#' \ln\left(1 + \frac{(r_t - \mu)^2}{\sigma_t^2 (\nu - 2)}\right) \right]}
#' in a form that keeps \eqn{\omega} positive, \eqn{\alpha} and \eqn{\beta} positive with
#' \eqn{\alpha + \beta} below 1, and \eqn{\nu} above 2: \eqn{\omega = e^{p_2}},
#' \eqn{\alpha + \beta = 0.999 / (1 + e^{-p_3})},
#' \eqn{\alpha = (\alpha + \beta) / (1 + e^{-p_4})} and \eqn{\nu = 2.05 + e^{p_5}}, with
#' \eqn{p_1, \ldots, p_5} free.
#' @param r numeric vector of daily returns, in percent
#' @return list with `mu`, `omega`, `alpha`, `beta`, `nu` and `start`, the variance of the
#'   first day, or `NULL` when the fit fails
#' @export
#' @examples
#' set.seed(1)
#' compute_garch_fit(
#'   r = rnorm(1000, sd = 3)
#' )[c("alpha", "beta", "nu")]
compute_garch_fit <- function(r) {
  start <- stats::var(r)
  unpack <- function(p) {
    persistence <- 0.999 * stats::plogis(p[3])
    share <- stats::plogis(p[4])
    list(mu = p[1], omega = exp(p[2]), alpha = persistence * share, beta = persistence * (1 - share), nu = 2.05 + exp(p[5]))
  }
  minus_log_likelihood <- function(p) {
    m <- unpack(p)
    variance <- compute_garch_variance(e = r - m$mu, omega = m$omega, alpha = m$alpha, beta = m$beta, start = start)
    nu <- m$nu
    value <- -sum(
      lgamma((nu + 1) / 2) - lgamma(nu / 2) - 0.5 * log(pi * (nu - 2)) - 0.5 * log(variance) -
        (nu + 1) / 2 * log1p((r - m$mu)^2 / (variance * (nu - 2)))
    )
    if (is.finite(value)) value else 1e10
  }
  # from a typical fit: persistence 0.95, of which a tenth from the last day's move, nu = 5
  first <- c(mean(r), log(start * 0.05), stats::qlogis(0.95 / 0.999), stats::qlogis(0.1), log(5 - 2.05))
  fit <- tryCatch(stats::optim(first, minus_log_likelihood, method = "BFGS", control = list(maxit = 500)), error = function(e) NULL)
  if (is.null(fit) || fit$convergence != 0) {
    return(NULL)
  }
  result <- c(lapply(unpack(fit$par), unname), list(start = start))
  return(result)
}
##########################################################################################
# DESCRIBE HOW RARE A MOVE IS
##########################################################################################
#' @title Describe how rare a move is
#' @description Describes a move in words, by how often a move that large happens.
#' @details The thresholds are in days, as crypto trades every day: a move seen about every
#' month or more often is normal, less often than monthly but more than once a year
#' unusual, once in 1 to 10 years rare, and rarer than that very rare.
#' @param one_in_days a move this large happens about once in so many days
#' @param up `TRUE` for a rise, `FALSE` for a fall
#' @return character string such as "rare fall", or `NA`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_move_verdict(
#'   one_in_days = c(12, 400, 5000),
#'   up = c(TRUE, FALSE, FALSE)
#' )
generate_move_verdict <- function(one_in_days, up) {
  word <- cut(one_in_days, c(-Inf, 30, year_days, 10 * year_days, Inf), c("normal", "unusual", "rare", "very rare"), right = FALSE)
  result <- ifelse(is.na(one_in_days), NA_character_, paste(word, ifelse(up, "rise", "fall")))
  return(result)
}
##########################################################################################
# NAME THE VOLATILITY LEVEL FROM ITS PERCENTILE
##########################################################################################
#' @title Name the volatility level from its percentile
#' @description Names a volatility by where it falls among the coin's past periods of the
#' same length.
#' @param percentile where the volatility falls among all the coin's past periods of the
#'   same length, from 0 to 100
#' @return "normal" below the 60th percentile, "elevated" to the 85th, "high" to the 95th
#'   and "extreme" above it
#' @keywords internal
#' @examples
#' golemcrypto:::generate_volatility_level(percentile = c(40, 70, 90, 99))
generate_volatility_level <- function(percentile) {
  result <- as.character(cut(percentile, c(-Inf, 60, 85, 95, Inf), c("normal", "elevated", "high", "extreme")))
  return(result)
}
##########################################################################################
# T QUANTILE
##########################################################################################
#' @title Compute a quantile of the Student-t distribution scaled to a variance of 1
#' @description Computes the quantile of the Student-t distribution, scaled to a variance
#' of 1, for each probability.
#' @details With \eqn{t_{\nu, p}} the quantile of the Student-t distribution with
#' \eqn{\nu} degrees of freedom, the quantile is
#' \deqn{q_p = t_{\nu, p} \sqrt{\frac{\nu - 2}{\nu}}}
#' @param p numeric vector of probabilities
#' @param nu degrees of freedom, above 2
#' @return the quantiles, in standard deviations
#' @keywords internal
#' @examples
#' golemcrypto:::compute_t_quantile(p = c(0.025, 0.975), nu = 4)
compute_t_quantile <- function(p, nu) {
  result <- stats::qt(p, nu) * sqrt((nu - 2) / nu)
  return(result)
}
##########################################################################################
# FIXED SEED
##########################################################################################
#' @title Run code with a fixed random seed
#' @description Runs code with a fixed random seed and puts the random state of the R
#' session back afterwards, so the code does not change the random numbers of the user.
#' @details The random numbers repeat from one run to the next.
#' @param seed integer for [set.seed()]
#' @param code the code to run
#' @return the value of `code`
#' @keywords internal
#' @examples
#' golemcrypto:::with_seed(seed = 1, code = runif(2))
with_seed <- function(seed, code) {
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  if (had_seed) {
    old <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
  }
  on.exit(if (had_seed) assign(".Random.seed", old, envir = globalenv()) else rm(".Random.seed", envir = globalenv()))
  set.seed(seed)
  return(code)
}
##########################################################################################
# GARCH FORECAST
##########################################################################################
#' @title Forecast a GARCH model for the next days
#' @description Forecasts the variance the model expects for each of the next days, and the
#' range of the return from the last close to the end of each day.
#' @details The variance of the next day is known from the last day,
#' \deqn{\sigma_{T+1}^2 = \omega + \alpha e_T^2 + \beta \sigma_T^2}
#' and later days fall back to the long-run variance
#' \eqn{\bar{\sigma}^2 = \omega / (1 - \alpha - \beta)} at the rate \eqn{\alpha + \beta} a
#' day:
#' \deqn{E[\sigma_{T+h}^2] = \bar{\sigma}^2 + (\alpha + \beta)^{h - 1}
#' \left(\sigma_{T+1}^2 - \bar{\sigma}^2\right)}
#' The log return from the last close to the end of day \eqn{h} is
#' \eqn{R_h = \sum_{i=1}^{h} (\mu + e_{T+i})}. The range of the next day is exact, from the
#' Student-t distribution of the model,
#' \deqn{R_1 = \mu + \sigma_{T+1} q_p}
#' with \eqn{q_p} from [compute_t_quantile()]; the ranges of the later days come from `paths`
#' simulated paths of the model, with a fixed seed so that they do not change from one run
#' to the next.
#' @param garch model from [compute_garch_fit()]
#' @param e_last the last day's return minus `mu`, in percent
#' @param variance_last variance the model expected for the last day
#' @param days number of days to forecast
#' @param level probability of the range, such as 0.95
#' @param paths number of simulated paths
#' @return data frame with a row per day and the columns `day`, `sigma` (the daily standard
#'   deviation the model expects, in percent) and the quantiles of the log return from the
#'   last close, in percent: `low` and `high` for the range of probability `level`, `low_50`
#'   and `high_50` for the middle half, and `median`
#' @export
#' @examples
#' garch <- list(mu = 0.05, omega = 0.4, alpha = 0.1, beta = 0.85, nu = 4)
#' compute_garch_forecast(
#'   garch = garch, e_last = -5, variance_last = 6, days = 7,
#'   level = 0.95
#' )
compute_garch_forecast <- function(garch, e_last, variance_last, days, level, paths = 50000) {
  outer <- (1 - level) / 2
  probs <- c(outer, 0.25, 0.5, 0.75, 1 - outer)
  scale <- sqrt((garch$nu - 2) / garch$nu)
  variance <- garch$omega + garch$alpha * e_last^2 + garch$beta * variance_last
  total <- with_seed(seed = 1, code = {
    s2 <- rep(variance, paths)
    cumulative <- 0
    total <- matrix(0, paths, days)
    for (h in seq_len(days)) {
      e <- sqrt(s2) * stats::rt(paths, garch$nu) * scale
      cumulative <- cumulative + garch$mu + e
      total[, h] <- cumulative
      s2 <- garch$omega + garch$alpha * e^2 + garch$beta * s2
    }
    total
  })
  q <- matrix(apply(total, 2, stats::quantile, probs = probs, names = FALSE), nrow = days, byrow = TRUE)
  # the first day needs no simulation: its return is mu + sigma * z
  q[1, ] <- garch$mu + sqrt(variance) * compute_t_quantile(p = probs, nu = garch$nu)
  colnames(q) <- c("low", "low_50", "median", "high_50", "high")
  long_run <- garch$omega / (1 - garch$alpha - garch$beta)
  expected <- long_run + (garch$alpha + garch$beta)^(seq_len(days) - 1) * (variance - long_run)
  result <- data.frame(day = seq_len(days), sigma = sqrt(expected), q)
  return(result)
}
##########################################################################################
# VALUE AT RISK
##########################################################################################
#' @title Compute the value at risk and expected shortfall of a day
#' @description Computes, for a day whose log return, in percent, is \eqn{\mu + \sigma z}
#' with \eqn{z} from the Student-t distribution scaled to a variance of 1, the loss
#' exceeded with probability `1 - level` and the average loss beyond it.
#' @details The loss is the price fall in percent, so it cannot exceed 100:
#' \deqn{L(z) = 100 \left(1 - e^{(\mu + \sigma z) / 100}\right)}
#' The value at risk is \eqn{L(q)}, with \eqn{q} the quantile of probability `1 - level`
#' from [compute_t_quantile()]. The expected shortfall is the average loss beyond it,
#' \deqn{\mathrm{ES} = \frac{1}{1 - \ell} \int_{-\infty}^{q} L(z) f(z) \, dz}
#' where \eqn{\ell} is `level` and \eqn{f} the density of the scaled Student-t
#' distribution.
#' @param mu,sigma mean and standard deviation of the log return, in percent
#' @param nu degrees of freedom, above 2
#' @param level probability, such as 0.95 for the worst 5% of days
#' @return list with `var` and `es`, in percent
#' @export
#' @examples
#' compute_garch_risk(mu = 0, sigma = 2.5, nu = 4, level = 0.95)
compute_garch_risk <- function(mu, sigma, nu, level) {
  tail <- 1 - level
  scale <- sqrt((nu - 2) / nu)
  q <- compute_t_quantile(p = tail, nu = nu)
  loss <- function(z) 100 * (1 - exp((mu + sigma * z) / 100))
  density <- function(z) stats::dt(z / scale, nu) / scale
  es <- stats::integrate(function(z) loss(z) * density(z), -Inf, q)$value / tail
  result <- list(var = loss(q), es = es)
  return(result)
}
##########################################################################################
# KUPIEC TEST
##########################################################################################
#' @title Test a value at risk with Kupiec's test
#' @description Tests whether the value at risk is exceeded as often as it should be, with
#' the likelihood ratio test of Kupiec (1995).
#' @details The test compares the share of days with a loss beyond the value at risk,
#' \eqn{\hat{p} = x / n}, with the share it promises, \eqn{p}, such as 5%. With
#' \eqn{x} exceedances in \eqn{n} days and
#' \eqn{\ln L(q) = (n - x) \ln(1 - q) + x \ln q}, the statistic is
#' \deqn{LR = 2 \left[ \ln L(\hat{p}) - \ln L(p) \right]}
#' which follows a chi-squared distribution with 1 degree of freedom when the value at
#' risk is right. The result is its upper tail probability.
#' @param exceedances number of days with a loss beyond the value at risk
#' @param days number of days tested
#' @param p share of days it should be exceeded on, such as 0.05
#' @return p-value of the test
#' @export
#' @examples
#' compute_kupiec_test(
#'   exceedances = c(18, 40),
#'   days = 365,
#'   p = 0.05
#' )
compute_kupiec_test <- function(exceedances, days, p) {
  result <- vapply(exceedances, function(x) {
    rate <- x / days
    log_lik <- function(q) (if (x < days) (days - x) * log(1 - q) else 0) + (if (x > 0) x * log(q) else 0)
    stats::pchisq(2 * (log_lik(rate) - log_lik(p)), df = 1, lower.tail = FALSE)
  }, numeric(1))
  return(result)
}
##########################################################################################
# VOLUME RATIO
##########################################################################################
#' @title Compute the volume of each day against the days before it
#' @description Computes each day's volume divided by the median volume of the `days` days
#' before it: 2 is twice the usual volume of the time, 0.5 half of it.
#' @details The median keeps a single busy day from raising the bar, and the ratio follows
#' the coin's volume as it grows over the years. Days without volume (0 or missing, as
#' 'CoinMarketCap' has for the earliest days of some coins) are left out, and a day needs
#' volume on two thirds of the days before it:
#' \deqn{\mathrm{ratio}_t = \frac{v_t}{\mathrm{median}(v_{t-d}, \ldots, v_{t-1})}}
#' where \eqn{d} is `days`.
#' @param volume numeric vector of daily volumes, sorted by date
#' @param days number of days before each day to compare with
#' @return numeric vector as long as `volume`, `NA` where there is no ratio
#' @export
#' @examples
#' compute_volume_ratio(
#'   volume = c(rep(100, 30), 300, 50),
#'   days = 30
#' )
compute_volume_ratio <- function(volume, days = 30) {
  volume[!is.finite(volume) | volume <= 0] <- NA
  n <- length(volume)
  if (n <= days) {
    return(rep(NA_real_, n))
  }
  # a row per day from day days + 1: the day, then the days before it, latest first
  window <- stats::embed(volume, days + 1)
  usual <- apply(window[, -1, drop = FALSE], 1, function(x) {
    if (sum(!is.na(x)) >= 2 / 3 * days) stats::median(x, na.rm = TRUE) else NA_real_
  })
  result <- c(rep(NA_real_, days), window[, 1] / usual)
  return(result)
}
##########################################################################################
# DESCRIBE HOW RARE A VOLUME IS
##########################################################################################
#' @title Describe how rare a volume is
#' @description Describes a volume in words, by how often a volume that far from usual
#' comes.
#' @param one_in_days a volume this far from usual comes about once in so many days
#' @return "normal", "unusual", "rare" or "very rare", with the thresholds of
#'   [generate_move_verdict()], or `NA`
#' @keywords internal
#' @examples
#' golemcrypto:::generate_volume_verdict(one_in_days = c(10, 100, 1000, 5000))
generate_volume_verdict <- function(one_in_days) {
  result <- as.character(cut(one_in_days, c(-Inf, 30, year_days, 10 * year_days, Inf), c("normal", "unusual", "rare", "very rare"), right = FALSE))
  return(result)
}
##########################################################################################
# ANALYZE THE VOLATILITY OF A COIN
##########################################################################################
#' @title Analyze the volatility of a coin
#' @description Analyzes whether the recent volatility of a coin is normal, from the daily
#' log returns of its price history, in three parts: the last month, the last days and the
#' next days.
#' @details The analysis starts from the daily log returns
#' \deqn{r_t = \ln\frac{c_t}{c_{t-1}}}
#' where \eqn{c_t} is the close of day \eqn{t}, and shows them as percent changes,
#' \eqn{100 (e^{x} - 1)}.
#'
#' **The last month** (`month_days` days, 30 by default): its volatility, the sample
#' standard deviation \eqn{s_m} of its \eqn{m} daily returns annualized with 365 days,
#' \deqn{\sigma_{month} = s_m \sqrt{365}}
#' against the year before it and against every past period of the same length; an F test
#' of whether its variance is larger than that of the year before,
#' \deqn{F = \frac{s_m^2}{s_{year}^2}}
#' and the Fligner-Killeen test, which is robust to a few extreme days, of whether it
#' differs; its largest daily move in standard deviations of the year before,
#' \eqn{\max |r_t| / s_{year}}; and its return against every past period of the same length.
#'
#' **The last days** (`recent_days` days): their return against every past period of as
#' many days; the same, in standard deviations of the year before, for \eqn{k} days
#' \deqn{z = \frac{\sum_{i=1}^{k} r_{n-k+i}}{s_{year} \sqrt{k}}}
#' where \eqn{s_{year}} is the standard deviation of the 365 days before the \eqn{k} days;
#' a GARCH(1,1) model with Student-t errors (see [compute_garch_fit()]), fitted to the
#' `garch_years` years before them, which judges each day against the volatility the model
#' expected for it given the days before,
#' \deqn{z_t = \frac{e_t}{\sigma_t}}
#' with \eqn{e_t} the return of the day in percent minus the mean of the model and
#' \eqn{\sigma_t} from [compute_garch_variance()], and for the days together
#' \deqn{z = \frac{\sum_t e_t}{\sqrt{\sum_t \sigma_t^2}}}
#' where each is turned into how often a move that large comes with [compute_tail_probability()];
#' and each day's volume against the `volume_days` days before it (see [compute_volume_ratio()]),
#' judged by how often the coin's volume was as far from usual.
#'
#' **The next days** (`forecast_days` days): the same model, with its variance brought up
#' to the last day, forecasts the volatility and the range of the price (see
#' [compute_garch_forecast()]), and gives the value at risk and the expected shortfall of the next
#' day (see [compute_garch_risk()]). A Kupiec test (see [compute_kupiec_test()]) checks how often the
#' model's value at risk was exceeded over the last year. The value at risk and expected
#' shortfall of the last year's daily returns are given without the model too: with
#' \eqn{R} the percent changes of the last 365 days, \eqn{q} their quantile of probability
#' \eqn{1 - \ell}, and \eqn{\ell} the `level`,
#' \deqn{\mathrm{VaR} = -q \qquad \mathrm{ES} = -\mathrm{mean}(R \mid R \le q)}
#' The model's value at risk for each day of the series is
#' \eqn{100 (1 - e^{(\mu + \sigma_t q_{1-\ell}) / 100})}, with \eqn{q_{1-\ell}} from
#' [compute_t_quantile()].
#' @param history price history of one coin from [get_history()], sorted by date; the
#'   comparisons use the whole history, so pass all of it
#' @param month_days days of the volatility window, the "month": 30, or for example 7 for
#'   the last week or 90 for the last quarter
#' @param recent_days days in the recent move, such as 1 for the last day alone
#' @param garch_years years of history to fit the GARCH model to
#' @param forecast_days days to forecast
#' @param level probability of the forecast ranges, and of the value at risk: 0.95 is the
#'   95% range and the worst 5% of days
#' @param volume_days days before each day whose median volume the day's volume is compared
#'   with
#' @return `NULL` when the history is not longer than a year and the longer of `month_days`
#'   and `recent_days`, or the price did not move at all in the year before the month or the
#'   last days, otherwise a list with
#'   * `coin`, `first_date` and `last_date`;
#'   * `month`: a list of the month's measures, see the code;
#'   * `recent`: a list of the measures of the last days, with a `days` data frame of each
#'     day's return, GARCH measures, `volume`, `volume_ratio` and `volume_one_in_days` (`NA`
#'     without volume);
#'   * `garch`: the fitted model, or `NULL` when it could not be fitted or there are fewer
#'     than 500 days before the last days;
#'   * `forecast`: `NULL` without a model, otherwise a list with `days`, a data frame with a
#'     row per day ahead: its `date`, `sigma` (the daily standard deviation the model
#'     expects, in percent) and the closes `low`, `low_50`, `median`, `high_50` and `high`
#'     of the ranges (see [compute_garch_forecast()]); `sigma` and `sigma_long_run`, the daily
#'     standard deviation expected for the next day and in the long run; `half_life`, the
#'     days for the volatility to get halfway back to the long run; `var` and `es`, the
#'     value at risk and expected shortfall of the next day; and `backtest`, the `days`,
#'     `exceedances` and `p_value` of the Kupiec test;
#'   * `history_risk`: `var` and `es` of the daily returns of the last `days` (365) days, in
#'     percent;
#'   * `series`: a data frame with a row per day and the columns `date`, `close`, `volume`,
#'     `return_pct`, `volume_ratio` (see [compute_volume_ratio()]), `volatility_month` (of the
#'     `month_days` days up to the day, annualized, in percent), `garch_sigma` (the daily
#'     standard deviation the model expected, in percent), `garch_z` (the day's move in
#'     those standard deviations) and `garch_var` (the model's value at risk for the day, in
#'     percent);
#'   * `settings`: `month_days`, `recent_days`, `garch_years`, `forecast_days`, `level` and
#'     `volume_days`
#' @importFrom stats sd median var var.test fligner.test quantile
#' @importFrom utils tail head
#' @export
#' @examples
#' # a coin of 1,500 days;
#' # get_history() returns the history of a real coin in this form
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2020-01-01") + 0:1499,
#'   close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
#' )
#' analysis <- compute_volatility_analysis(history = history)
#' analysis$month$level
#' analysis$recent$days
#' analysis$forecast$days
#' generate_volatility_text(analysis = analysis)
#' # the volatility of the last week, and the move of the last day
#' week <- compute_volatility_analysis(
#'   history = history,
#'   month_days = 7,
#'   recent_days = 1
#' )
#' generate_volatility_text(analysis = week)$month$headline
compute_volatility_analysis <- function(history, month_days = 30, recent_days = 2, garch_years = 4,
                                        forecast_days = 7, level = 0.95, volume_days = 30) {
  check_one(history = history)
  history <- history[is.finite(history$close) & history$close > 0, ]
  r <- diff(log(history$close))
  dates <- history$timestamp[-1]
  n <- length(r)
  if (n < year_days + max(month_days, recent_days) + 1) {
    return(NULL)
  }
  # a price that did not move in the year before has no standard deviation to compare with
  if (stats::sd(r[(n - month_days - year_days + 1):(n - month_days)]) == 0 ||
    stats::sd(r[(n - recent_days - year_days + 1):(n - recent_days)]) == 0) {
    return(NULL)
  }
  pct <- function(x) 100 * (exp(x) - 1)
  # the standard deviation of the year that ends the day before each day
  year_sd <- compute_lagged_values(x = compute_rolling_sd(x = r, width = year_days), days = 1)

  # ---- the last month --------------------------------------------------------------
  m <- month_days
  last_month <- utils::tail(r, m)
  year_before <- r[(n - m - year_days + 1):(n - m)]
  volatility_month <- compute_rolling_sd(x = r, width = m) * sqrt(year_days)
  volatility_now <- stats::sd(last_month) * sqrt(year_days)
  month_return <- compute_rolling_sum(x = r, width = m)
  biggest <- which.max(abs(last_month))
  biggest_sigma <- abs(last_month[biggest]) / stats::sd(year_before)
  p_value <- function(test) tryCatch(test()$p.value, error = function(e) NA_real_)
  volatility_percentile <- 100 * mean(volatility_month <= volatility_now, na.rm = TRUE)
  month <- list(
    from = dates[n - m + 1],
    return_pct = pct(sum(last_month)),
    return_percentile = 100 * mean(month_return <= sum(last_month), na.rm = TRUE),
    volatility = 100 * volatility_now,
    volatility_year_before = 100 * stats::sd(year_before) * sqrt(year_days),
    volatility_median = 100 * stats::median(volatility_month, na.rm = TRUE),
    volatility_percentile = volatility_percentile,
    level = generate_volatility_level(percentile = volatility_percentile),
    variance_ratio = stats::var(last_month) / stats::var(year_before),
    p_f = p_value(function() stats::var.test(last_month, year_before, alternative = "greater")),
    p_fligner = p_value(function() stats::fligner.test(list(year_before, last_month))),
    biggest_date = dates[n - m + biggest],
    biggest_pct = pct(last_month[biggest]),
    biggest_sigma = biggest_sigma,
    # how many days a year moved at least as many standard deviations of their year before
    biggest_per_year = year_days * mean(abs(r) / year_sd >= biggest_sigma, na.rm = TRUE)
  )

  # ---- the last days ---------------------------------------------------------------
  k <- recent_days
  last_days <- utils::tail(r, k)
  move <- sum(last_days)
  moves <- compute_rolling_sum(x = r, width = k)
  as_extreme <- function(x, value) if (value < 0) x <= value else x >= value
  z_move <- move / (stats::sd(r[(n - k - year_days + 1):(n - k)]) * sqrt(k))
  z_moves <- moves / (compute_lagged_values(x = compute_rolling_sd(x = r, width = year_days), days = k) * sqrt(k))
  recent <- list(
    from = dates[n - k + 1],
    return_pct = pct(move),
    percentile = 100 * mean(moves <= move, na.rm = TRUE),
    per_year = year_days * mean(as_extreme(moves, move), na.rm = TRUE),
    z = z_move,
    z_per_year = year_days * mean(as_extreme(z_moves, z_move), na.rm = TRUE),
    days = data.frame(
      date = utils::tail(dates, k), return_pct = pct(last_days), garch_z = NA_real_, one_in_days = NA_real_,
      volume = NA_real_, volume_ratio = NA_real_, volume_one_in_days = NA_real_
    ),
    garch_z = NA_real_,
    one_in_days = NA_real_
  )

  # ---- GARCH, fitted to the years before the last days ------------------------------
  window <- max(1, n - k - garch_years * year_days + 1):n
  train <- 100 * r[utils::head(window, -k)]
  garch <- if (length(train) >= 500) compute_garch_fit(r = train)
  series <- data.frame(
    date = history$timestamp,
    close = history$close,
    volume = if (is.null(history$volume)) NA_real_ else history$volume,
    return_pct = c(NA, pct(r)),
    volume_ratio = if (is.null(history$volume)) NA_real_ else compute_volume_ratio(volume = history$volume, days = volume_days),
    volatility_month = c(NA, 100 * volatility_month),
    garch_sigma = NA_real_,
    garch_z = NA_real_,
    garch_var = NA_real_
  )
  # ---- volume of the last days, against how often the coin's volume was as far from usual
  ratios <- series$volume_ratio[is.finite(series$volume_ratio)]
  last_ratio <- utils::tail(series$volume_ratio, k)
  if (length(ratios) > 0 && all(is.finite(last_ratio))) {
    recent$days$volume <- utils::tail(series$volume, k)
    recent$days$volume_ratio <- last_ratio
    recent$days$volume_one_in_days <- 1 / vapply(last_ratio, function(x) mean(if (x >= 1) ratios >= x else ratios <= x), numeric(1))
  }

  # ---- value at risk of the last year, without a model --------------------------------
  last_year <- pct(utils::tail(r, year_days))
  cutoff <- stats::quantile(last_year, 1 - level, names = FALSE)
  history_risk <- list(var = -cutoff, es = -mean(last_year[last_year <= cutoff]), days = year_days)

  forecast <- NULL
  if (!is.null(garch)) {
    e <- 100 * r[window] - garch$mu
    sigma <- sqrt(compute_garch_variance(e = e, omega = garch$omega, alpha = garch$alpha, beta = garch$beta, start = garch$start))
    series$garch_sigma[window + 1] <- sigma
    series$garch_z[window + 1] <- e / sigma
    z <- utils::tail(e / sigma, k)
    recent$days$garch_z <- z
    recent$days$one_in_days <- 1 / compute_tail_probability(z = z, nu = garch$nu)
    recent$garch_z <- sum(utils::tail(e, k)) / sqrt(sum(utils::tail(sigma, k)^2))
    recent$one_in_days <- 1 / compute_tail_probability(z = recent$garch_z, nu = garch$nu)

    # ---- the next days, from the same model brought up to the last day -----------------
    q <- compute_t_quantile(p = 1 - level, nu = garch$nu)
    series$garch_var[window + 1] <- 100 * (1 - exp((garch$mu + sigma * q) / 100))
    ahead <- compute_garch_forecast(garch = garch, e_last = utils::tail(e, 1), variance_last = utils::tail(sigma, 1)^2, days = forecast_days, level = level)
    last_close <- utils::tail(history$close, 1)
    prices <- c("low", "low_50", "median", "high_50", "high")
    ahead[prices] <- last_close * exp(ahead[prices] / 100)
    ahead <- data.frame(date = utils::tail(history$timestamp, 1) + ahead$day, ahead[c("sigma", prices)])
    risk <- compute_garch_risk(mu = garch$mu, sigma = ahead$sigma[1], nu = garch$nu, level = level)
    # the model's value at risk against the last year's days, the last ones included
    tested <- utils::tail(e / sigma, min(year_days, length(sigma)))
    exceedances <- sum(tested < q)
    persistence <- garch$alpha + garch$beta
    forecast <- list(
      days = ahead,
      sigma = ahead$sigma[1],
      sigma_long_run = sqrt(garch$omega / (1 - persistence)),
      half_life = log(0.5) / log(persistence),
      var = risk$var,
      es = risk$es,
      backtest = list(days = length(tested), exceedances = exceedances, p_value = compute_kupiec_test(exceedances = exceedances, days = length(tested), p = 1 - level))
    )
  }

  result <- list(
    coin = unique(history$name_symbol),
    first_date = history$timestamp[1],
    last_date = utils::tail(history$timestamp, 1),
    month = month,
    recent = recent,
    garch = garch,
    forecast = forecast,
    history_risk = history_risk,
    series = series,
    settings = list(
      month_days = month_days, recent_days = recent_days, garch_years = garch_years,
      forecast_days = forecast_days, level = level, volume_days = volume_days
    )
  )
  return(result)
}
##########################################################################################
# VOLATILITY CSV
##########################################################################################
#' @title Compute the daily data of a volatility analysis as one table
#' @description Computes one table from the `series` of [compute_volatility_analysis()] with the days of its
#' forecast, for the CSV button of the Volatility tab.
#' @param analysis result of [compute_volatility_analysis()]
#' @return data frame with a row per day, sorted by date: the columns of `series`, and the
#'   forecast columns `forecast_sigma`, `forecast_low`, `forecast_low_50`,
#'   `forecast_median`, `forecast_high_50` and `forecast_high`, which are filled on the days
#'   ahead only; without a forecast, `series` alone
#' @keywords internal
#' @examples
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2020-01-01") + 0:1499,
#'   close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
#' )
#' analysis <- compute_volatility_analysis(history = history)
#' utils::tail(golemcrypto:::compute_volatility_daily(analysis = analysis), 10)
compute_volatility_daily <- function(analysis) {
  if (is.null(analysis$forecast)) {
    return(analysis$series)
  }
  ahead <- analysis$forecast$days
  names(ahead)[-1] <- paste0("forecast_", names(ahead)[-1])
  result <- merge(analysis$series, ahead, by = "date", all = TRUE)
  return(result)
}
##########################################################################################
# TEXT FORMATS
##########################################################################################
#' @title Format a number for the volatility text
#' @description Formats a number with a fixed number of decimals and a comma between the
#' thousands.
#' @param x numeric vector
#' @param digits number of decimals
#' @return character vector
#' @noRd
#' @examples
#' \dontrun{
#' format_number(x = 1234.567)
#' format_number(x = 1234.567, digits = 0)
#' }
format_number <- function(x, digits = 1) {
  result <- formatC(x, format = "f", digits = digits, big.mark = ",")
  return(result)
}
#' @title Format a number with its sign
#' @description Formats a number with a plus or a minus sign, and a minus sign that is not
#' a hyphen.
#' @param x numeric vector
#' @param digits number of decimals
#' @return character vector
#' @noRd
#' @examples
#' \dontrun{
#' format_signed(x = 2.345)
#' format_signed(x = -2.345, digits = 2)
#' }
format_signed <- function(x, digits = 1) {
  x <- round(x, digits)
  result <- paste0(ifelse(x > 0, "+", ifelse(x < 0, "\u2212", "")), format_number(x = abs(x), digits = digits))
  return(result)
}
#' @title Format a number as an ordinal
#' @description Formats a number with its ordinal suffix, such as 1st, 2nd or 11th.
#' @param x numeric vector
#' @return character vector
#' @noRd
#' @examples
#' \dontrun{
#' format_ordinal(x = c(1, 2, 3, 4, 11, 22))
#' }
format_ordinal <- function(x) {
  x <- round(x)
  suffix <- ifelse(x %% 100 %in% 11:13, "th", c("th", "st", "nd", "rd", rep("th", 6))[x %% 10 + 1])
  result <- paste0(x, suffix)
  return(result)
}
#' @title Put an article before a word
#' @description Puts "a" or "an" before each word, by its first letter.
#' @param x character vector
#' @return character vector
#' @noRd
#' @examples
#' \dontrun{
#' str_with_article(x = c("increase", "decrease"))
#' }
str_with_article <- function(x) {
  result <- paste(ifelse(grepl("^[aeiou]", x), "an", "a"), x)
  return(result)
}
#' @title Join words into a list with "and"
#' @description Joins words with commas and "and" before the last.
#' @param x character vector
#' @return character string
#' @noRd
#' @examples
#' \dontrun{
#' str_and_list(x = c("day", "week", "month"))
#' str_and_list(x = c("day", "week"))
#' }
str_and_list <- function(x) {
  if (length(x) <= 2) {
    result <- paste(x, collapse = " and ")
  } else {
    result <- paste0(paste(utils::head(x, -1), collapse = ", "), " and ", utils::tail(x, 1))
  }
  return(result)
}
##########################################################################################
# WRITE A DATE SHORT
##########################################################################################
#' @title Write a date short
#' @description Writes a date as the day and the abbreviated month, such as 9 Nov.
#' @param date date vector
#' @return character vector
#' @noRd
#' @examples
#' golemcrypto:::format_short_date(date = as.Date("2021-11-09"))
format_short_date <- function(date) {
  result <- paste(as.integer(format(date, "%d")), month.abb[as.integer(format(date, "%m"))])
  return(result)
}
##########################################################################################
# WRITE A VOLUME IN WORDS
##########################################################################################
#' @title Write a volume in words
#' @description Writes a volume in dollars with the unit of its size: tn, bn, m or k.
#' @param x numeric vector of volumes
#' @return character vector
#' @noRd
#' @examples
#' golemcrypto:::format_volume(x = c(3.4e9, 950))
format_volume <- function(x) {
  units <- c(tn = 1e12, bn = 1e9, m = 1e6, k = 1e3)
  result <- vapply(x, function(value) {
    i <- which(value >= units)[1]
    if (is.na(i)) paste0("$", format_number(x = value, digits = 0)) else paste0("$", format_number(x = value / units[i]), names(units)[i])
  }, character(1), USE.NAMES = FALSE)
  return(result)
}
##########################################################################################
# WRITE A PRICE
##########################################################################################
#' @title Write a price
#' @description Writes a price in dollars with the decimals that suit its size.
#' @param x numeric vector of prices
#' @return character vector
#' @noRd
#' @examples
#' golemcrypto:::format_price(x = c(64250.5, 0.00012345))
format_price <- function(x) {
  result <- vapply(x, function(value) {
    if (value >= 1000) {
      paste0("$", format_number(x = value, digits = 0))
    } else if (value >= 1) {
      paste0("$", format_number(x = value, digits = 2))
    } else {
      paste0("$", format(signif(value, 4), scientific = FALSE))
    }
  }, character(1), USE.NAMES = FALSE)
  return(result)
}
##########################################################################################
# DESCRIBE HOW OFTEN SOMETHING HAPPENS
##########################################################################################
#' @title Describe how often something happens
#' @description Describes in words how many times a year something happens.
#' @param per_year times a year
#' @return character string such as "about 3 times a year" or "about once every 4 years"
#' @keywords internal
#' @examples
#' golemcrypto:::format_how_often(per_year = c(0, 0.25, 3))
format_how_often <- function(per_year) {
  result <- vapply(per_year, function(f) {
    if (is.na(f)) {
      NA_character_
    } else if (f <= 0) {
      "never before in its history"
    } else if (f >= 1.05) {
      paste("about", format_number(x = f, digits = if (f >= 10) 0 else 1), "times a year")
    } else if (f >= 0.95) {
      "about once a year"
    } else {
      paste("about once every", format_number(x = 1 / f), "years")
    }
  }, character(1))
  return(result)
}
##########################################################################################
# DESCRIBE A VOLATILITY ANALYSIS IN WORDS
##########################################################################################
#' @title Describe a volatility analysis in words
#' @description Builds sentences from the numbers of [compute_volatility_analysis()], for the
#' Volatility tab.
#' @param analysis result of [compute_volatility_analysis()]
#' @return list with `month`, `recent` and `forecast`, each with a `headline` and `points`,
#'   a character vector of sentences
#' @export
#' @examples
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2020-01-01") + 0:1499,
#'   close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
#' )
#' analysis <- compute_volatility_analysis(history = history)
#' generate_volatility_text(analysis = analysis)
generate_volatility_text <- function(analysis) {
  m <- analysis$month
  since <- format(analysis$first_date, "%Y")
  days <- analysis$settings$month_days
  # the window is a month by default, and a period of the days picked otherwise
  stretch <- if (days == 30) "month" else "period"
  significant <- function(p) isTRUE(p < 0.05)
  p_text <- function(p) if (is.na(p)) "n/a" else format(signif(p, 2), scientific = FALSE)
  comparison <- if (significant(m$p_f) && significant(m$p_fligner)) {
    sprintf("Its variance is %s times that of the year before, significant in both tests: the whole %s was rougher.", format_number(x = m$variance_ratio), stretch)
  } else if (significant(m$p_f)) {
    sprintf(
      "Its variance is %s times that of the year before (F test p = %s), but the robust Fligner test finds no difference (p = %s): a few very large days, not a rougher %s overall.",
      format_number(x = m$variance_ratio), p_text(m$p_f), p_text(m$p_fligner), stretch
    )
  } else {
    sprintf("No significant difference from the year before (variance ratio %s, p = %s and %s).", format_number(x = m$variance_ratio, digits = 2), p_text(m$p_f), p_text(m$p_fligner))
  }
  big_word <- if (m$biggest_per_year < 1) "rare" else if (m$biggest_per_year < 3) "unusual" else "common"
  return_word <- if (m$return_percentile < 5 || m$return_percentile > 95) {
    paste0("one of the most extreme ", stretch, "s")
  } else if (m$return_percentile < 15) {
    paste("a weak", stretch)
  } else if (m$return_percentile > 85) {
    paste("a strong", stretch)
  } else {
    paste("an ordinary", stretch)
  }
  month <- list(
    headline = sprintf("Volatility of the last %d days: %s", days, m$level),
    points = c(
      sprintf(
        "%s%% a year, against %s%% in the year before and a median of %s%% for all %d-day periods since %s: the %s percentile.",
        format_number(x = m$volatility), format_number(x = m$volatility_year_before), format_number(x = m$volatility_median), days, since, format_ordinal(x = m$volatility_percentile)
      ),
      comparison,
      sprintf(
        "The largest day, %s (%s%%), was %s standard deviations of the year before: %s, as days that large come %s.",
        format_short_date(date = m$biggest_date), format_signed(x = m$biggest_pct, digits = 2), format_number(x = m$biggest_sigma), big_word, format_how_often(per_year = m$biggest_per_year)
      ),
      sprintf(
        "The return of the %d days, %s%%, is in the %s percentile of all %d-day periods: %s.",
        days, format_signed(x = m$return_pct), format_ordinal(x = m$return_percentile), days, return_word
      )
    )
  )

  r <- analysis$recent
  k <- analysis$settings$recent_days
  up <- r$return_pct > 0
  day_moves <- paste0(format_short_date(date = r$days$date), " ", format_signed(x = r$days$return_pct, digits = 2), "%", collapse = ", ")
  # without the model, the rarity comes from the moves in standard deviations of their year before
  one_in <- if (is.na(r$one_in_days)) year_days / r$z_per_year else r$one_in_days
  points <- c(
    if (k > 1) sprintf("Day by day: %s.", day_moves),
    sprintf(
      "Since %s, %s moves this large came %s (the %s percentile).",
      since, if (k == 1) "daily" else paste0(k, "-day"), format_how_often(per_year = r$per_year), format_ordinal(x = r$percentile)
    ),
    sprintf(
      "Against the volatility of the year before, the move is %s standard deviations, which came %s.",
      format_signed(x = r$z), format_how_often(per_year = r$z_per_year)
    )
  )
  if (!is.na(r$garch_z)) {
    z <- r$days$garch_z
    opposite <- if (length(z) > 1 && length(unique(sign(z))) > 1) " The days went opposite ways, so they partly cancel out." else ""
    points <- c(points, sprintf(
      "A GARCH model fitted to the %d years before saw %s standard deviations%s, given the volatility it expected: about 1 in %s days.%s",
      analysis$settings$garch_years, str_and_list(x = format_signed(x = z)), if (k > 1) sprintf(" (%s together)", format_signed(x = r$garch_z)) else "",
      format_number(x = r$one_in_days, digits = 0), opposite
    ))
    if (length(z) > 1) {
      worst <- which.max(abs(z))
      d <- r$days[worst, ]
      points <- c(points, sprintf(
        "The most extreme single day, %s (%s%%), was %s standard deviations: %s, about 1 in %s days (%s).",
        format_short_date(date = d$date), format_signed(x = d$return_pct, digits = 2), format_signed(x = d$garch_z),
        str_with_article(x = generate_move_verdict(one_in_days = d$one_in_days, up = d$garch_z > 0)),
        format_number(x = d$one_in_days, digits = 0), format_how_often(per_year = year_days / d$one_in_days)
      ))
    }
  }
  v <- r$days
  if (all(is.finite(v$volume_ratio))) {
    d <- v[which.max(v$volume_one_in_days), ]
    verdict <- sprintf(
      "%s for the coin, as volume that far %s its month came %s.",
      generate_volume_verdict(one_in_days = d$volume_one_in_days), if (d$volume_ratio >= 1) "above" else "below", format_how_often(per_year = year_days / d$volume_one_in_days)
    )
    # a week of volumes and ratios is too long a list: their range and the most unusual day
    points <- c(points, if (k <= 3) {
      sprintf(
        "Volume: %s, %s times the median of the %d days before; %s is %s",
        str_and_list(x = paste(format_short_date(date = v$date), format_volume(x = v$volume))),
        str_and_list(x = format_number(x = v$volume_ratio)), analysis$settings$volume_days, format_short_date(date = d$date), verdict
      )
    } else {
      sprintf(
        "Volume: %s to %s times the median of the %d days before each day; the most unusual, %s (%s, %s times), is %s",
        format_number(x = min(v$volume_ratio)), format_number(x = max(v$volume_ratio)), analysis$settings$volume_days, format_short_date(date = d$date),
        format_volume(x = d$volume), format_number(x = d$volume_ratio), verdict
      )
    })
  }
  recent <- list(
    headline = if (k == 1) {
      sprintf("Last day, %s: %s%%, %s", format_short_date(date = r$days$date), format_signed(x = r$return_pct), str_with_article(x = generate_move_verdict(one_in_days = one_in, up = up)))
    } else {
      sprintf("Last %d days: %s%% together, %s", k, format_signed(x = r$return_pct), str_with_article(x = generate_move_verdict(one_in_days = one_in, up = up)))
    },
    points = points
  )

  result <- list(month = month, recent = recent, forecast = generate_forecast_text(analysis = analysis, p_text = p_text))
  return(result)
}
##########################################################################################
# DESCRIBE THE FORECAST AND THE VALUE AT RISK IN WORDS
##########################################################################################
#' @title Describe the forecast and the value at risk in words
#' @description Builds the third card of the Volatility tab, see [generate_volatility_text()].
#' @param analysis result of [compute_volatility_analysis()]
#' @param p_text function that formats a p-value
#' @return list with a `headline` and `points`, a character vector of sentences
#' @importFrom utils tail
#' @keywords internal
#' @examples
#' set.seed(1)
#' history <- data.frame(
#'   name_symbol = "Alpha (A)",
#'   timestamp = as.Date("2020-01-01") + 0:1499,
#'   close = 100 * exp(cumsum(rnorm(1500, sd = 0.03)))
#' )
#' analysis <- compute_volatility_analysis(history = history)
#' golemcrypto:::generate_forecast_text(analysis = analysis, p_text = format)
generate_forecast_text <- function(analysis, p_text) {
  level <- round(100 * analysis$settings$level)
  worst <- 100 - level
  h <- analysis$history_risk
  last_year <- sprintf(
    "In the last year, the worst %d%% of days lost at least %s%%, and %s%% on average.",
    worst, format_number(x = h$var), format_number(x = h$es)
  )
  f <- analysis$forecast
  if (is.null(f)) {
    return(list(
      headline = sprintf("Value at risk: the worst %d%% of days lost at least %s%%", worst, format_number(x = h$var)),
      points = c(last_year, "No forecast: the GARCH model needs 500 days of history before the last days.")
    ))
  }
  close <- utils::tail(analysis$series$close, 1)
  change <- function(price) 100 * (price / close - 1)
  first <- f$days[1, ]
  last <- f$days[nrow(f$days), ]
  # relative to the model's own long run: with fat tails its standard deviation is larger than
  # the 30-day volatility of the first card, so the two numbers side by side would mislead
  ratio <- f$sigma / f$sigma_long_run
  long_run <- sprintf("its long-run level of the last %d years", analysis$settings$garch_years)
  trend <- if (abs(ratio - 1) < 0.05) {
    sprintf("The model expects the volatility on %s to be close to %s.", format_short_date(date = first$date), long_run)
  } else {
    sprintf(
      "The model expects the volatility on %s to be %s%% %s %s: it should %s, halfway in %s days.",
      format_short_date(date = first$date), format_number(x = 100 * abs(ratio - 1), digits = 0), if (ratio > 1) "above" else "below", long_run,
      if (ratio > 1) "ease" else "rise toward it", format_number(x = f$half_life, digits = 0)
    )
  }
  b <- f$backtest
  rate <- 100 * b$exceedances / b$days
  calibration <- if (is.na(b$p_value) || b$p_value >= 0.05) {
    sprintf("in line with the %d%% expected", worst)
  } else if (rate > worst) {
    "more often than expected: the model understates the risk"
  } else {
    "less often than expected: the model overstates the risk"
  }
  result <- list(
    headline = sprintf(
      "Expected move on %s (%d%% range): %s%% to %s%%",
      format_short_date(date = first$date), level, format_signed(x = change(first$low)), format_signed(x = change(first$high))
    ),
    points = c(
      sprintf(
        "Over the next %d days, to %s (%d%% range): %s%% to %s%%, a close between %s and %s.",
        nrow(f$days), format_short_date(date = last$date), level, format_signed(x = change(last$low)), format_signed(x = change(last$high)),
        format_price(x = last$low), format_price(x = last$high)
      ),
      trend,
      sprintf(
        "Value at risk: on 1 day in %d, the loss on %s would exceed %s%%, and average %s%% on those days (the %d%% VaR and expected shortfall).",
        round(100 / worst), format_short_date(date = first$date), format_number(x = f$var), format_number(x = f$es), level
      ),
      last_year,
      sprintf(
        "Check: losses beyond the model's daily VaR came on %d of the last %d days (%s%%), %s (Kupiec test p = %s).",
        b$exceedances, b$days, format_number(x = rate), calibration, p_text(b$p_value)
      )
    )
  )
  return(result)
}
