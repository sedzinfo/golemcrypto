# Package index

## App

- [`run_app()`](https://sedzinfo.github.io/golemcrypto/reference/run_app.md)
  : Launch the Crypto Time Series Analyzer

## Data

- [`get_coins()`](https://sedzinfo.github.io/golemcrypto/reference/get_coins.md)
  : List the active coins
- [`get_history()`](https://sedzinfo.github.io/golemcrypto/reference/get_history.md)
  : Get the daily price history of coins
- [`get_listings()`](https://sedzinfo.github.io/golemcrypto/reference/get_listings.md)
  : Get the latest market listings

## Calculations

- [`compute_normalized_prices()`](https://sedzinfo.github.io/golemcrypto/reference/compute_normalized_prices.md)
  : Normalize close prices to 100
- [`compute_relative_prices()`](https://sedzinfo.github.io/golemcrypto/reference/compute_relative_prices.md)
  : Compute normalized prices relative to one of the coins
- [`compute_monthly_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_monthly_returns.md)
  : Compute monthly returns of a coin
- [`compute_moving_average()`](https://sedzinfo.github.io/golemcrypto/reference/compute_moving_average.md)
  : Compute the moving average of prices
- [`compute_bollinger_bands()`](https://sedzinfo.github.io/golemcrypto/reference/compute_bollinger_bands.md)
  : Compute Bollinger bands of prices
- [`compute_rsi()`](https://sedzinfo.github.io/golemcrypto/reference/compute_rsi.md)
  : Compute the relative strength index of prices
- [`compute_drawdown()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown.md)
  : Compute the drawdown of prices
- [`compute_drawdown_episodes()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_episodes.md)
  : Split a price history into falls
- [`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)
  : Analyze the drawdowns of a coin
- [`generate_drawdown_text()`](https://sedzinfo.github.io/golemcrypto/reference/generate_drawdown_text.md)
  : Write the drawdown analysis in words
- [`compute_volatility_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volatility_analysis.md)
  : Analyze the volatility of a coin
- [`generate_volatility_text()`](https://sedzinfo.github.io/golemcrypto/reference/generate_volatility_text.md)
  : Describe a volatility analysis in words
- [`compute_garch_fit()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_fit.md)
  : Fit a GARCH(1,1) model with Student-t errors
- [`compute_garch_variance()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_variance.md)
  : Compute the conditional variance of a GARCH(1,1) model
- [`compute_garch_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_forecast.md)
  : Forecast a GARCH model for the next days
- [`compute_garch_risk()`](https://sedzinfo.github.io/golemcrypto/reference/compute_garch_risk.md)
  : Compute the value at risk and expected shortfall of a day
- [`compute_kupiec_test()`](https://sedzinfo.github.io/golemcrypto/reference/compute_kupiec_test.md)
  : Test a value at risk with Kupiec's test
- [`compute_volume_ratio()`](https://sedzinfo.github.io/golemcrypto/reference/compute_volume_ratio.md)
  : Compute the volume of each day against the days before it
- [`compute_seasonal_returns()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonal_returns.md)
  : Compute the returns of the periods of a coin
- [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)
  : Analyze the seasonality of a coin
- [`generate_seasonality_text()`](https://sedzinfo.github.io/golemcrypto/reference/generate_seasonality_text.md)
  : Write the seasonality analysis in words

## Charts and tables

- [`plot_timeseries()`](https://sedzinfo.github.io/golemcrypto/reference/plot_timeseries.md)
  : Plot the candlestick chart of a coin
- [`plot_compare()`](https://sedzinfo.github.io/golemcrypto/reference/plot_compare.md)
  : Plot normalized close prices
- [`plot_returns_calendar()`](https://sedzinfo.github.io/golemcrypto/reference/plot_returns_calendar.md)
  : Plot the heat map of monthly returns by year
- [`plot_volatility()`](https://sedzinfo.github.io/golemcrypto/reference/plot_volatility.md)
  : Plot the volatility of a coin
- [`plot_forecast()`](https://sedzinfo.github.io/golemcrypto/reference/plot_forecast.md)
  : Plot the forecast of a coin
- [`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md)
  : Plot the falls of a coin from its high
- [`plot_seasonality()`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md)
  : Plot the seasonality of a coin
- [`plot_treemap()`](https://sedzinfo.github.io/golemcrypto/reference/plot_treemap.md)
  : Plot the treemap of the top 100 coins
- [`generate_listings_table()`](https://sedzinfo.github.io/golemcrypto/reference/generate_listings_table.md)
  : Tabulate the market listings
- [`generate_drawdown_table()`](https://sedzinfo.github.io/golemcrypto/reference/generate_drawdown_table.md)
  : Tabulate the falls of a coin
- [`generate_seasonality_table()`](https://sedzinfo.github.io/golemcrypto/reference/generate_seasonality_table.md)
  : Tabulate the seasonality of a coin
