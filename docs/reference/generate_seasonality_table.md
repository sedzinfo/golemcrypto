# Tabulate the seasonality of a coin

Builds a table with a row per group of
[`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md),
in their natural order, with the numbers of the chart of
[`plot_seasonality()`](https://sedzinfo.github.io/golemcrypto/reference/plot_seasonality.md).

## Usage

``` r
generate_seasonality_table(analysis)
```

## Arguments

- analysis:

  the result of
  [`compute_seasonality_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_seasonality_analysis.md)

## Value

DT datatable

## Details

The mean and the median are shaded red below 0 and green above it, and
the share up red below 50% and green above it, more strongly the further
they are from the middle.

## Examples

``` r
set.seed(1)
prices <- data.frame(
  name = "Alpha",
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2024-01-01") + 0:799,
  close = 100 * exp(cumsum(rnorm(800, mean = 0.001, sd = 0.02)))
)
generate_seasonality_table(
  analysis = compute_seasonality_analysis(history = prices, period = "month")
)

{"x":{"filter":"none","vertical":false,"data":[["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],[2,3,2,2,2,2,2,2,2,2,2,2],[2.194654715338451,8.205605133741342,-4.785003881402555,13.7178836874997,-11.36159471865553,13.94313350872884,4.983328168576295,-3.677853604115849,1.394616077376432,0.1345130926026235,-2.775283287824243,3.070436106100483],[2.194654715338451,8.349502344568105,-4.785003881402555,13.7178836874997,-11.36159471865553,13.94313350872884,4.983328168576295,-3.677853604115849,1.394616077376432,0.1345130926026235,-2.775283287824243,3.070436106100483],[100,100,50,100,0,100,100,50,50,50,50,100],[3.818190105228636,8.4903625780697,9.015121966365625,17.05884294187392,-8.943437377392073,17.18933766069803,7.591036618334357,0.9945889733580904,6.35105603686732,14.58899970121637,7.699809716769224,4.335931956873984],[0.571119325448266,7.77695047858622,-18.58512972917073,10.37692443312548,-13.77975205991899,10.69692935675965,2.375619718818234,-8.350296181589789,-3.561823882114457,-14.31997351601112,-13.25037629241771,1.804940255326981]],"container":"<table class=\"display\">\n  <thead>\n    <tr>\n      <th>Month<\/th>\n      <th>Returns<\/th>\n      <th>Mean<\/th>\n      <th>Median<\/th>\n      <th>Up<\/th>\n      <th>Best<\/th>\n      <th>Worst<\/th>\n    <\/tr>\n  <\/thead>\n<\/table>","options":{"dom":"t","pageLength":12,"order":[],"columnDefs":[{"targets":4,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 0, 3, \",\", \".\", false, null);\n  }"},{"targets":2,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 1, 3, \",\", \".\", false, null);\n  }"},{"targets":3,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 1, 3, \",\", \".\", false, null);\n  }"},{"targets":5,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 1, 3, \",\", \".\", false, null);\n  }"},{"targets":6,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 1, 3, \",\", \".\", false, null);\n  }"},{"targets":[1,2,3,4,5,6],"className":"dt-right"},{"name":"Month","targets":0},{"name":"Returns","targets":1},{"name":"Mean","targets":2},{"name":"Median","targets":3},{"name":"Up","targets":4},{"name":"Best","targets":5},{"name":"Worst","targets":6}],"autoWidth":false,"orderClasses":false,"lengthMenu":[10,12,25,50,100],"rowCallback":"function(row, data, displayNum, displayIndex, dataIndex) {\nvar value=data[2]; $(this.api().cell(row, 2).node()).css({'background-color':isNaN(parseFloat(value)) ? '' : value <= -12.5488 ? \"rgba(220,53,69,0.750)\" : value <= -9.7602 ? \"rgba(220,53,69,0.600)\" : value <= -6.9716 ? \"rgba(220,53,69,0.450)\" : value <= -4.1829 ? \"rgba(220,53,69,0.300)\" : value <= -1.3943 ? \"rgba(220,53,69,0.150)\" : value <= 1.3943 ? \"rgba(25,135,84,0.000)\" : value <= 4.1829 ? \"rgba(25,135,84,0.150)\" : value <= 6.9716 ? \"rgba(25,135,84,0.300)\" : value <= 9.7602 ? \"rgba(25,135,84,0.450)\" : value <= 12.5488 ? \"rgba(25,135,84,0.600)\" : \"rgba(25,135,84,0.750)\"});\nvar value=data[3]; $(this.api().cell(row, 3).node()).css({'background-color':isNaN(parseFloat(value)) ? '' : value <= -12.5488 ? \"rgba(220,53,69,0.750)\" : value <= -9.7602 ? \"rgba(220,53,69,0.600)\" : value <= -6.9716 ? \"rgba(220,53,69,0.450)\" : value <= -4.1829 ? \"rgba(220,53,69,0.300)\" : value <= -1.3943 ? \"rgba(220,53,69,0.150)\" : value <= 1.3943 ? \"rgba(25,135,84,0.000)\" : value <= 4.1829 ? \"rgba(25,135,84,0.150)\" : value <= 6.9716 ? \"rgba(25,135,84,0.300)\" : value <= 9.7602 ? \"rgba(25,135,84,0.450)\" : value <= 12.5488 ? \"rgba(25,135,84,0.600)\" : \"rgba(25,135,84,0.750)\"});\nvar value=data[4]; $(this.api().cell(row, 4).node()).css({'background-color':isNaN(parseFloat(value)) ? '' : value <= 5 ? \"rgba(220,53,69,0.750)\" : value <= 15 ? \"rgba(220,53,69,0.600)\" : value <= 25 ? \"rgba(220,53,69,0.450)\" : value <= 35 ? \"rgba(220,53,69,0.300)\" : value <= 45 ? \"rgba(220,53,69,0.150)\" : value <= 55 ? \"rgba(25,135,84,0.000)\" : value <= 65 ? \"rgba(25,135,84,0.150)\" : value <= 75 ? \"rgba(25,135,84,0.300)\" : value <= 85 ? \"rgba(25,135,84,0.450)\" : value <= 95 ? \"rgba(25,135,84,0.600)\" : \"rgba(25,135,84,0.750)\"});\n}"},"selection":{"mode":"none","selected":null,"target":"row","selectable":null}},"evals":["options.columnDefs.0.render","options.columnDefs.1.render","options.columnDefs.2.render","options.columnDefs.3.render","options.columnDefs.4.render","options.rowCallback"],"jsHooks":[]}
```
