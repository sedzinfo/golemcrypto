##########################################################################################
# USER INTERFACE
##########################################################################################
#' @title Build the user interface of the app
#' @description Builds a navbar page with one tab per module, a light/dark mode toggle and,
#'   with `keep_alive`, a hidden output that answers the keep-alive pings.
#' @param coins data frame of coins from `get_coins()`, for the coin pickers
#' @param top_coins coin labels sorted by market cap, for the default selection of the Compare
#'   tab
#' @param analytics `TRUE` to add Google Analytics and its cookie banner, see
#'   `analytics_resources()`
#' @param keep_alive `TRUE` to ping the server every 15 seconds while the page is open, so
#'   that proxies do not close idle connections
#' @return `tagList` with the whole page
#' @noRd
#' @examples
#' \dontrun{
#' coins <- get_coins()
#' shiny::shinyApp(
#'   ui = app_ui(coins = coins, top_coins = get_listings()$data$name_symbol),
#'   server = app_server(coins = coins)
#' )
#' }
app_ui <- function(coins, top_coins, analytics = FALSE, keep_alive = TRUE) {
  app_name <- "Crypto Time Series Analyzer"
  result <- tagList(
    add_external_resources(analytics = analytics, keep_alive = keep_alive),
    bslib::page_navbar(
      title = app_name,
      window_title = app_name,
      theme = bslib::bs_theme(version = 5, primary = "#F7931A"),
      # keep the fixed plot heights instead of squeezing the plots to the window
      fillable = FALSE,
      footer = if (analytics) analytics_footer(),
      tabPanel("Timeseries", mod_timeseries_ui(id = "timeseries", coins = coins)),
      tabPanel("Compare", mod_compare_ui(id = "compare", coins = coins, top_coins = top_coins)),
      tabPanel("Top 100", mod_top100_ui(id = "top100")),
      tabPanel("Treemap", mod_treemap_ui(id = "treemap")),
      tabPanel("Returns calendar", mod_returns_calendar_ui(id = "returns_calendar")),
      tabPanel("Seasonality", mod_seasonality_ui(id = "seasonality")),
      tabPanel("Volatility", mod_volatility_ui(id = "volatility")),
      tabPanel("Drawdowns", mod_drawdowns_ui(id = "drawdowns")),
      tabPanel("About", mod_about_ui(id = "about")),
      bslib::nav_spacer(),
      bslib::nav_item(bslib::input_dark_mode(id = "dark_mode"))
    ),
    # rendering this output makes the server answer the keep-alive pings
    if (keep_alive) div(style = "display:none", textOutput("keep_alive"))
  )
  return(result)
}
##########################################################################################
# APP DESCRIPTION
##########################################################################################
#' @title Set the address and description of the live app
#' @description Sets the address, title, description and image of the live app, for search
#'   engines and link previews.
#' @details Used by `add_external_resources()` for the description that search engines show
#'   and the Open Graph tags of the preview that other sites show for a link to the app.
#'   `title` is the window title that `app_ui()` gives the page, and `image` the first
#'   screenshot of the README.
#' @noRd
#' @examples
#' \dontrun{
#' app_meta$title
#' names(app_meta)
#' }
app_meta <- list(
  url = "https://sedzinfo-golemcrypto.share.connect.posit.cloud/",
  title = "Crypto Time Series Analyzer",
  description = "Explore cryptocurrency prices since 2013 with interactive candlestick charts, the top 100 coins by market cap, returns, volatility and drawdowns.",
  image = "https://raw.githubusercontent.com/sedzinfo/golemcrypto/main/man/figures/crypto1.png"
)
##########################################################################################
# ADD EXTERNAL RESOURCES TO THE APP
##########################################################################################
#' @title Add external resources to the app
#' @description Serves `inst/app/www` under the `www/` path and adds the description and Open
#'   Graph tags of `app_meta`, the favicon, the stylesheets and two short scripts to the head
#'   of the page.
#' @details One script closes the menu of a phone when a tab is picked, and the other fits the
#'   charts of a tab to the page when the tab opens. The keep-alive script and Google Analytics
#'   are added when asked for.
#' @param analytics `TRUE` to add Google Analytics and its cookie banner
#' @param keep_alive `TRUE` to add the script that pings the server every 15 seconds
#' @return `tags$head()` tag
#' @noRd
#' @examples
#' # what the app adds to the head of the page
#' head <- golemcrypto:::add_external_resources(
#'   analytics = FALSE,
#'   keep_alive = TRUE
#' )
#' cat(htmltools::renderTags(head)$head)
add_external_resources <- function(analytics = FALSE, keep_alive = TRUE) {
  addResourcePath("www", app_sys("app/www"))
  result <- tags$head(
    tags$meta(name = "description", content = app_meta$description),
    tags$meta(property = "og:type", content = "website"),
    tags$meta(property = "og:site_name", content = "sedzinfo"),
    tags$meta(property = "og:title", content = app_meta$title),
    tags$meta(property = "og:description", content = app_meta$description),
    tags$meta(property = "og:url", content = app_meta$url),
    tags$meta(property = "og:image", content = app_meta$image),
    tags$meta(name = "twitter:card", content = "summary_large_image"),
    tags$link(rel = "icon", type = "image/svg+xml", href = "www/favicon.svg"),
    shared_css(),
    tags$link(rel = "stylesheet", href = "www/styles.css"),
    # on a phone the tabs are in a menu that opens under the navigation bar and stays open
    # after a tab is picked, covering half of the screen: close it when a tab is picked
    # (on wider screens the tabs are not in an opened menu, and nothing happens)
    tags$script(HTML(
      "document.addEventListener('click', function (e) {
        var menu = document.querySelector('.navbar-collapse.show');
        if (menu && e.target.closest('.navbar-collapse a[data-bs-toggle=\"tab\"]'))
          bootstrap.Collapse.getOrCreateInstance(menu).hide();
      });"
    )),
    # a chart drawn while its tab is hidden, because the visitor left the tab before it had loaded
    # or right after a switch of the color mode, is 700 px wide, plotly's default, and stays so:
    # fit the charts of a tab to the page when the tab opens
    tags$script(HTML(
      "document.addEventListener('shown.bs.tab', function () {
        document.querySelectorAll('.tab-pane.active .js-plotly-plot').forEach(function (chart) {
          Plotly.Plots.resize(chart);
        });
      });"
    )),
    if (keep_alive) tags$script(src = paste0(shared_url, "keep_alive.js")),
    if (analytics) analytics_resources()
  )
  return(result)
}
