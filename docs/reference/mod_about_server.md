# Run the About tab

Draws the example of the linear and log axes in the light or dark mode
of the app.

## Usage

``` r
mod_about_server(id, dark_mode)
```

## Arguments

- id:

  module namespace id, a string, must match the id used in
  [`mod_about_ui()`](https://sedzinfo.github.io/golemcrypto/reference/mod_about_ui.md)

- dark_mode:

  reactive returning `"light"` or `"dark"`, the mode of the app

## Value

none; called for its side effect of registering the module server

## Examples

``` r
if (FALSE) { # interactive()
# the module on a page of its own, without the styles of the app
ui <- shiny::fluidPage(golemcrypto:::mod_about_ui(id = "about"))
server <- function(input, output, session) {
  golemcrypto:::mod_about_server(
    id = "about",
    dark_mode = shiny::reactive("light")
  )
}
shiny::shinyApp(ui = ui, server = server)
}
```
